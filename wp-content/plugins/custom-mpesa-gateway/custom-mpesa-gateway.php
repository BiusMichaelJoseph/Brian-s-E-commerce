<?php
/**
 * Plugin Name: Custom M-Pesa Gateway
 * Description: Custom M-Pesa payment gateway for WooCommerce
 * Version: 1.0
 * Author: Your Name
 */

// Prevent direct access
if (!defined('ABSPATH')) {
    exit;
}

// Add the gateway to WooCommerce
add_filter('woocommerce_payment_gateways', 'add_custom_mpesa_gateway');
function add_custom_mpesa_gateway($gateways) {
    $gateways[] = 'WC_Custom_Mpesa_Gateway';
    return $gateways;
}

// Initialize the gateway class
add_action('plugins_loaded', 'init_custom_mpesa_gateway');
function init_custom_mpesa_gateway() {
    
    if (!class_exists('WC_Payment_Gateway')) return;
    
    class WC_Custom_Mpesa_Gateway extends WC_Payment_Gateway {
        
        public function __construct() {
            $this->id = 'custom_mpesa';
            $this->icon = '';
            $this->has_fields = true;
            $this->method_title = 'M-Pesa';
            $this->method_description = 'Pay via M-Pesa STK Push';
            
            // Load the settings
            $this->init_form_fields();
            $this->init_settings();
            
            // Define user set variables
            $this->title = $this->get_option('title');
            $this->description = $this->get_option('description');
            $this->instructions = $this->get_option('instructions');
            
            // M-Pesa API credentials
            $this->consumer_key = $this->get_option('consumer_key');
            $this->consumer_secret = $this->get_option('consumer_secret');
            $this->shortcode = $this->get_option('shortcode');
            $this->passkey = $this->get_option('passkey');
            $this->callback_url = $this->get_option('callback_url');
            
            // Actions
            add_action('woocommerce_update_options_payment_gateways_' . $this->id, array($this, 'process_admin_options'));
            add_action('woocommerce_api_custom_mpesa_callback', array($this, 'handle_callback'));
        }
        
        public function init_form_fields() {
            $this->form_fields = array(
                'enabled' => array(
                    'title' => 'Enable/Disable',
                    'type' => 'checkbox',
                    'label' => 'Enable M-Pesa Payment',
                    'default' => 'yes'
                ),
                'title' => array(
                    'title' => 'Title',
                    'type' => 'text',
                    'description' => 'This controls the title which the user sees during checkout.',
                    'default' => 'M-Pesa',
                    'desc_tip' => true,
                ),
                'description' => array(
                    'title' => 'Description',
                    'type' => 'textarea',
                    'description' => 'Payment method description that the customer will see on your checkout.',
                    'default' => 'Pay securely via M-Pesa STK Push.'
                ),
                'consumer_key' => array(
                    'title' => 'Consumer Key',
                    'type' => 'text',
                    'description' => 'Your M-Pesa Daraja API Consumer Key'
                ),
                'consumer_secret' => array(
                    'title' => 'Consumer Secret',
                    'type' => 'text',
                    'description' => 'Your M-Pesa Daraja API Consumer Secret'
                ),
                'shortcode' => array(
                    'title' => 'Business Shortcode',
                    'type' => 'text',
                    'description' => 'Your M-Pesa Paybill or Till Number'
                ),
                'passkey' => array(
                    'title' => 'Passkey',
                    'type' => 'text',
                    'description' => 'Your M-Pesa API Passkey'
                )
            );
        }
        
        public function payment_fields() {
            echo '<p>' . $this->description . '</p>';
            echo '<div class="form-row">
                    <label for="mpesa_phone">M-Pesa Phone Number <span class="required">*</span></label>
                    <input type="text" class="input-text" name="mpesa_phone" id="mpesa_phone" placeholder="2547XXXXXXXX" />
                  </div>';
        }
        
        public function process_payment($order_id) {
            $order = wc_get_order($order_id);
            $phone = sanitize_text_field($_POST['mpesa_phone']);
            
            // Validate phone number
            if (empty($phone) || !preg_match('/^254[0-9]{9}$/', $phone)) {
                wc_add_notice('Please enter a valid M-Pesa phone number in format 2547XXXXXXXX', 'error');
                return false;
            }
            
            // Initiate STK Push
            $stk_result = $this->initiate_stk_push($order, $phone);
            
            if ($stk_result['success']) {
                // Mark as on-hold (waiting for payment)
                $order->update_status('on-hold', 'Awaiting M-Pesa payment confirmation.');
                
                // Store phone number and checkout request ID in order meta
                $order->update_meta_data('_mpesa_phone', $phone);
                $order->update_meta_data('_mpesa_checkout_request_id', $stk_result['checkout_request_id']);
                $order->save();
                
                // Empty cart
                WC()->cart->empty_cart();
                
                // Return thank you page redirect
                return array(
                    'result' => 'success',
                    'redirect' => $this->get_return_url($order)
                );
            } else {
                wc_add_notice('M-Pesa payment initiation failed: ' . $stk_result['message'], 'error');
                return false;
            }
        }
        
        private function initiate_stk_push($order, $phone) {
            // Get access token
            $access_token = $this->get_access_token();
            
            if (!$access_token) {
                return array('success' => false, 'message' => 'Failed to get access token');
            }
            
            // Prepare STK Push request
            $timestamp = date('YmdHis');
            $password = base64_encode($this->shortcode . $this->passkey . $timestamp);
            
            $payload = array(
                'BusinessShortCode' => $this->shortcode,
                'Password' => $password,
                'Timestamp' => $timestamp,
                'TransactionType' => 'CustomerPayBillOnline',
                'Amount' => $order->get_total(),
                'PartyA' => $phone,
                'PartyB' => $this->shortcode,
                'PhoneNumber' => $phone,
                'CallBackURL' => home_url('/wc-api/custom_mpesa_callback'),
                'AccountReference' => 'Order#' . $order->get_id(),
                'TransactionDesc' => 'Payment for Order #' . $order->get_id()
            );
            
            $response = wp_remote_post('https://sandbox.safaricom.co.ke/mpesa/stkpush/v1/processrequest', array(
                'headers' => array(
                    'Authorization' => 'Bearer ' . $access_token,
                    'Content-Type' => 'application/json'
                ),
                'body' => json_encode($payload),
                'timeout' => 30
            ));
            
            if (is_wp_error($response)) {
                return array('success' => false, 'message' => $response->get_error_message());
            }
            
            $body = json_decode(wp_remote_retrieve_body($response), true);
            
            if (isset($body['ResponseCode']) && $body['ResponseCode'] == '0') {
                return array(
                    'success' => true, 
                    'checkout_request_id' => $body['CheckoutRequestID'],
                    'message' => 'STK Push sent successfully'
                );
            } else {
                return array(
                    'success' => false, 
                    'message' => $body['errorMessage'] ?? 'Unknown error occurred'
                );
            }
        }
        
        private function get_access_token() {
            $credentials = base64_encode($this->consumer_key . ':' . $this->consumer_secret);
            
            $response = wp_remote_get('https://sandbox.safaricom.co.ke/oauth/v1/generate?grant_type=client_credentials', array(
                'headers' => array(
                    'Authorization' => 'Basic ' . $credentials
                )
            ));
            
            if (is_wp_error($response)) {
                return false;
            }
            
            $body = json_decode(wp_remote_retrieve_body($response), true);
            return $body['access_token'] ?? false;
        }
        
        public function handle_callback() {
            $callback_data = json_decode(file_get_contents('php://input'), true);
            
            if (isset($callback_data['Body']['stkCallback'])) {
                $callback = $callback_data['Body']['stkCallback'];
                $checkout_request_id = $callback['CheckoutRequestID'];
                
                // Find order by checkout request ID
                $orders = wc_get_orders(array(
                    'meta_key' => '_mpesa_checkout_request_id',
                    'meta_value' => $checkout_request_id,
                    'limit' => 1
                ));
                
                if (!empty($orders)) {
                    $order = $orders[0];
                    
                    if ($callback['ResultCode'] == 0) {
                        // Payment successful
                        $order->payment_complete();
                        $order->add_order_note('M-Pesa payment confirmed. Transaction ID: ' . 
                            $callback['CallbackMetadata']['Item'][1]['Value']);
                    } else {
                        // Payment failed
                        $order->update_status('failed', 'M-Pesa payment failed: ' . $callback['ResultDesc']);
                    }
                }
            }
            
            // Always return success to M-Pesa
            header('HTTP/1.1 200 OK');
            echo json_encode(['ResultCode' => 0, 'ResultDesc' => 'Success']);
            exit;
        }
    }
}
?>