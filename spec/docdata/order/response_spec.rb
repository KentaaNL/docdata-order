# frozen_string_literal: true

require 'spec_helper'

RSpec.describe Docdata::Order::Response do
  let(:savon_response) { Savon::Response.new(http, Savon::GlobalOptions.new, Savon::LocalOptions.new) }
  let(:http) { instance_double(HTTPI::Response, headers: {}, body: xml, error?: false) }

  describe 'create' do
    subject(:response) { Docdata::Order::CreateResponse.new(options, savon_response) }

    context 'with payment method iDEAL' do
      let(:options) { { merchant: { name: '12345' }, shopper: { language: 'nl' }, payment_method: Docdata::Order::PaymentMethod::IDEAL, issuer_id: 'ABNANL2A' } }
      let(:xml) { File.read('spec/fixtures/responses/create_success.xml') }

      it 'returns the order key' do
        expect(response.order_key).to eq('098F6BCD4621D373CADE4E832627B4F6')
      end

      it 'returns the redirect URL' do
        expect(response.redirect_url).to eq('https://secure.docdatapayments.com/ps/menu?command=show_payment_cluster&merchant_name=12345&client_language=nl&payment_cluster_key=098F6BCD4621D373CADE4E832627B4F6&default_pm=IDEAL&default_act=true&ideal_issuer_id=ABNANL2A')
      end
    end

    context 'with payment method Visa' do
      let(:options) { { merchant: { name: '12345' }, shopper: { language: 'nl' }, payment_method: Docdata::Order::PaymentMethod::VISA } }
      let(:xml) { File.read('spec/fixtures/responses/create_success.xml') }

      it 'returns the order key' do
        expect(response.order_key).to eq('098F6BCD4621D373CADE4E832627B4F6')
      end

      it 'returns the redirect URL' do
        expect(response.redirect_url).to eq('https://secure.docdatapayments.com/ps/menu?command=show_payment_cluster&merchant_name=12345&client_language=nl&payment_cluster_key=098F6BCD4621D373CADE4E832627B4F6&default_pm=VISA')
      end
    end

    context 'with payment method MasterCard' do
      let(:options) { { merchant: { name: '12345' }, shopper: { language: 'nl' }, payment_method: Docdata::Order::PaymentMethod::MASTER_CARD } }
      let(:xml) { File.read('spec/fixtures/responses/create_success.xml') }

      it 'returns the order key' do
        expect(response.order_key).to eq('098F6BCD4621D373CADE4E832627B4F6')
      end

      it 'returns the redirect URL' do
        expect(response.redirect_url).to eq('https://secure.docdatapayments.com/ps/menu?command=show_payment_cluster&merchant_name=12345&client_language=nl&payment_cluster_key=098F6BCD4621D373CADE4E832627B4F6&default_pm=MASTERCARD')
      end
    end

    context 'with payment method PayPal' do
      let(:options) { { merchant: { name: '12345' }, shopper: { language: 'nl' }, payment_method: Docdata::Order::PaymentMethod::PAYPAL } }
      let(:xml) { File.read('spec/fixtures/responses/create_success.xml') }

      it 'returns the order key' do
        expect(response.order_key).to eq('098F6BCD4621D373CADE4E832627B4F6')
      end

      it 'returns the redirect URL' do
        expect(response.redirect_url).to eq('https://secure.docdatapayments.com/ps/menu?command=show_payment_cluster&merchant_name=12345&client_language=nl&payment_cluster_key=098F6BCD4621D373CADE4E832627B4F6&default_pm=PAYPAL_EXPRESS_CHECKOUT&default_act=true')
      end
    end

    context 'with payment method Sofort' do
      let(:options) { { merchant: { name: '12345' }, shopper: { language: 'nl' }, payment_method: Docdata::Order::PaymentMethod::SOFORT } }
      let(:xml) { File.read('spec/fixtures/responses/create_success.xml') }

      it 'returns the order key' do
        expect(response.order_key).to eq('098F6BCD4621D373CADE4E832627B4F6')
      end

      it 'returns the redirect URL' do
        expect(response.redirect_url).to eq('https://secure.docdatapayments.com/ps/menu?command=show_payment_cluster&merchant_name=12345&client_language=nl&payment_cluster_key=098F6BCD4621D373CADE4E832627B4F6&default_pm=EBANKING&default_act=true')
      end
    end

    context 'with payment method Giropay' do
      let(:options) { { merchant: { name: '12345' }, shopper: { language: 'nl' }, payment_method: Docdata::Order::PaymentMethod::GIROPAY } }
      let(:xml) { File.read('spec/fixtures/responses/create_success.xml') }

      it 'returns the order key' do
        expect(response.order_key).to eq('098F6BCD4621D373CADE4E832627B4F6')
      end

      it 'returns the redirect URL' do
        expect(response.redirect_url).to eq('https://secure.docdatapayments.com/ps/menu?command=show_payment_cluster&merchant_name=12345&client_language=nl&payment_cluster_key=098F6BCD4621D373CADE4E832627B4F6&default_pm=GIROPAY')
      end
    end

    context 'without a payment method' do
      let(:options) { { merchant: { name: '12345' }, shopper: { language: 'nl' } } }
      let(:xml) { File.read('spec/fixtures/responses/create_success.xml') }

      it 'returns the redirect URL without a default payment method' do
        expect(response.redirect_url).to eq('https://secure.docdatapayments.com/ps/menu?command=show_payment_cluster&merchant_name=12345&client_language=nl&payment_cluster_key=098F6BCD4621D373CADE4E832627B4F6')
      end
    end

    context 'with a return URL' do
      let(:options) { { merchant: { name: '12345' }, shopper: { language: 'nl' }, return_url: 'https://example.com/payments/return' } }
      let(:xml) { File.read('spec/fixtures/responses/create_success.xml') }

      it 'adds a return URL with the status for each outcome' do
        redirect_url = response.redirect_url
        params = URI.decode_www_form(URI.parse(redirect_url).query).to_h

        expect(params).to include(
          'return_url_success' => 'https://example.com/payments/return?status=success',
          'return_url_canceled' => 'https://example.com/payments/return?status=cancelled',
          'return_url_pending' => 'https://example.com/payments/return?status=pending',
          'return_url_error' => 'https://example.com/payments/return?status=error'
        )
      end

      it 'URL-encodes the return URLs in the redirect URL' do
        expect(response.redirect_url).to include('return_url_success=https%3A%2F%2Fexample.com%2Fpayments%2Freturn%3Fstatus%3Dsuccess')
      end
    end

    context 'with a return URL that has query parameters' do
      let(:options) { { merchant: { name: '12345' }, shopper: { language: 'nl' }, return_url: 'https://example.com/payment_return?order=42&lang=nl' } }
      let(:xml) { File.read('spec/fixtures/responses/create_success.xml') }
      let(:params) { URI.decode_www_form(URI.parse(response.redirect_url).query).to_h }

      it 'keeps the existing query parameters and appends the status' do
        expect(params).to include(
          'return_url_success' => 'https://example.com/payment_return?order=42&lang=nl&status=success',
          'return_url_canceled' => 'https://example.com/payment_return?order=42&lang=nl&status=cancelled',
          'return_url_pending' => 'https://example.com/payment_return?order=42&lang=nl&status=pending',
          'return_url_error' => 'https://example.com/payment_return?order=42&lang=nl&status=error'
        )
      end
    end

    context 'without a return URL' do
      let(:options) { { merchant: { name: '12345' }, shopper: { language: 'nl' } } }
      let(:xml) { File.read('spec/fixtures/responses/create_success.xml') }
      let(:params) { URI.decode_www_form(URI.parse(response.redirect_url).query).to_h }

      it 'does not add return URLs' do
        expect(params.keys).not_to include('return_url_success', 'return_url_canceled', 'return_url_pending', 'return_url_error')
      end
    end
  end

  describe 'start' do
    subject(:response) { Docdata::Order::StartResponse.new({}, savon_response) }

    let(:xml) { File.read('spec/fixtures/responses/start_success.xml') }

    it 'returns the payment ID' do
      expect(response.payment_id).to eq('12345678')
    end

    it 'returns the payment status' do
      expect(response.payment_status).to eq('AUTHORIZED')
    end
  end

  describe 'status' do
    subject(:response) { Docdata::Order::ExtendedStatusResponse.new({}, savon_response) }

    context 'with cancelled iDEAL order' do
      let(:xml) { File.read('spec/fixtures/responses/status_success_ideal_cancelled.xml') }

      it 'returns the exchanged to currency' do
        expect(response.exchanged_to).to eq('EUR')
      end

      it 'returns the registered amount' do
        expect(response.total_registered).to eq(1.0)
      end

      it 'returns the payment ID' do
        expect(response.payment_id).to eq('12345678')
      end

      it 'returns the payment method' do
        expect(response.payment_method).to eq(Docdata::Order::PaymentMethod::IDEAL)
      end

      it 'returns the payment status' do
        expect(response.paid?).to be false
        expect(response.refunded?).to be false
        expect(response.charged_back?).to be false
        expect(response.reversed?).to be false
        expect(response.cancelled?).to be true
        expect(response.failed?).to be false
        expect(response.started?).to be false
      end

      it 'returns the consumer details' do
        expect(response.consumer_name).to eq('Onderheuvel')
        expect(response.consumer_iban).to eq('NL44RABO0123456789')
        expect(response.consumer_bic).to eq('RABONL2U')
      end
    end

    context 'with failed Visa authentication' do
      let(:xml) { File.read('spec/fixtures/responses/status_success_visa_failed.xml') }

      it 'returns the payment method' do
        expect(response.payment_method).to eq(Docdata::Order::PaymentMethod::VISA)
      end

      it 'returns the authorization status' do
        expect(response.authorization_status).to eq('AUTHENTICATION_FAILED')
      end

      it 'returns the payment status' do
        expect(response.paid?).to be false
        expect(response.refunded?).to be false
        expect(response.charged_back?).to be false
        expect(response.reversed?).to be false
        expect(response.cancelled?).to be false
        expect(response.failed?).to be true
        expect(response.started?).to be false
      end
    end

    context 'with multiple payments' do
      let(:xml) { File.read('spec/fixtures/responses/status_success_multiple_payments.xml') }

      it 'returns the payment with the highest ID' do
        expect(response.payment_id).to eq('100000000')
        expect(response.authorization_status).to eq('AUTHORIZED')
      end
    end

    context 'with paid iDEAL order' do
      let(:xml) { File.read('spec/fixtures/responses/status_success_ideal_paid.xml') }

      it 'returns the authorized amount' do
        expect(response.authorization_amount).to eq(1.0)
      end

      it 'returns the authorized currency' do
        expect(response.authorization_currency).to eq('EUR')
      end

      it 'returns the exchanged to currency' do
        expect(response.exchanged_to).to eq('EUR')
      end

      it 'returns the registered amount' do
        expect(response.total_registered).to eq(1.0)
      end

      it 'returns the acquirer approved amount' do
        expect(response.total_acquirer_approved).to eq(1.0)
      end

      it 'returns the captured amount' do
        expect(response.total_captured).to eq(1.0)
      end

      it 'returns the payment ID' do
        expect(response.payment_id).to eq('12345678')
      end

      it 'returns the payment method' do
        expect(response.payment_method).to eq(Docdata::Order::PaymentMethod::IDEAL)
      end

      it 'returns the payment status' do
        expect(response.paid?).to be true
        expect(response.refunded?).to be false
        expect(response.charged_back?).to be false
        expect(response.reversed?).to be false
        expect(response.cancelled?).to be false
        expect(response.failed?).to be false
        expect(response.started?).to be false
      end

      it 'returns the consumer details' do
        expect(response.consumer_name).to eq('Onderheuvel')
        expect(response.consumer_iban).to eq('NL44RABO0123456789')
        expect(response.consumer_bic).to eq('RABONL2U')
      end
    end

    context 'with paid AMEX order' do
      let(:xml) { File.read('spec/fixtures/responses/status_success_amex_paid.xml') }

      it 'returns the authorized amount' do
        expect(response.authorization_amount).to eq(1.0)
      end

      it 'returns the authorized currency' do
        expect(response.authorization_currency).to eq('EUR')
      end

      it 'returns the exchanged to currency' do
        expect(response.exchanged_to).to eq('SEK')
      end

      it 'returns the registered amount' do
        expect(response.total_registered).to eq(10.0)
      end

      it 'returns the acquirer approved amount' do
        expect(response.total_acquirer_approved).to eq(10.0)
      end

      it 'returns the payment ID' do
        expect(response.payment_id).to eq('12345678')
      end

      it 'returns the payment method' do
        expect(response.payment_method).to eq(Docdata::Order::PaymentMethod::AMERICAN_EXPRESS)
      end

      it 'returns the payment status' do
        expect(response.paid?).to be true
        expect(response.refunded?).to be false
        expect(response.charged_back?).to be false
        expect(response.reversed?).to be false
        expect(response.cancelled?).to be false
        expect(response.failed?).to be false
        expect(response.started?).to be false
      end
    end

    context 'with pending SEPA direct debit order' do
      let(:xml) { File.read('spec/fixtures/responses/status_success_sepa_dd_pending.xml') }

      it 'returns the authorized amount' do
        expect(response.authorization_amount).to eq(1.0)
      end

      it 'returns the authorized currency' do
        expect(response.authorization_currency).to eq('EUR')
      end

      it 'returns the exchanged to currency' do
        expect(response.exchanged_to).to eq('EUR')
      end

      it 'returns the registered amount' do
        expect(response.total_registered).to eq(1.0)
      end

      it 'returns the acquirer pending amount' do
        expect(response.total_acquirer_pending).to eq(1.0)
      end

      it 'returns the payment ID' do
        expect(response.payment_id).to eq('12345678')
      end

      it 'returns the payment method' do
        expect(response.payment_method).to eq(Docdata::Order::PaymentMethod::SEPA_DIRECT_DEBIT)
      end

      it 'returns the payment status' do
        expect(response.paid?).to be false
        expect(response.refunded?).to be false
        expect(response.charged_back?).to be false
        expect(response.reversed?).to be false
        expect(response.cancelled?).to be false
        expect(response.failed?).to be false
        expect(response.started?).to be true
      end

      it 'returns the consumer details' do
        expect(response.consumer_name).to be_nil
        expect(response.consumer_iban).to eq('NL44RABO0123456789')
        expect(response.consumer_bic).to be_nil
      end

      it 'returns the mandate number' do
        expect(response.mandate_number).to eq('ddps-123456789012345678')
      end
    end

    context 'with paid Bancontact order' do
      let(:xml) { File.read('spec/fixtures/responses/status_success_bancontact_paid.xml') }

      it 'returns the authorized amount' do
        expect(response.authorization_amount).to eq(1.0)
      end

      it 'returns the authorized currency' do
        expect(response.authorization_currency).to eq('EUR')
      end

      it 'returns the exchanged to currency' do
        expect(response.exchanged_to).to eq('EUR')
      end

      it 'returns the registered amount' do
        expect(response.total_registered).to eq(1.0)
      end

      it 'returns the acquirer approved amount' do
        expect(response.total_acquirer_approved).to eq(1.0)
      end

      it 'returns the payment ID' do
        expect(response.payment_id).to eq('12345678')
      end

      it 'returns the payment method' do
        expect(response.payment_method).to eq(Docdata::Order::PaymentMethod::BANCONTACT)
      end

      it 'returns the payment status' do
        expect(response.paid?).to be true
        expect(response.refunded?).to be false
        expect(response.charged_back?).to be false
        expect(response.reversed?).to be false
        expect(response.cancelled?).to be false
        expect(response.failed?).to be false
        expect(response.started?).to be false
      end
    end

    context 'with paid Sofort order' do
      let(:xml) { File.read('spec/fixtures/responses/status_success_sofort_paid.xml') }

      it 'returns the authorized amount' do
        expect(response.authorization_amount).to eq(1.0)
      end

      it 'returns the authorized currency' do
        expect(response.authorization_currency).to eq('EUR')
      end

      it 'returns the exchanged to currency' do
        expect(response.exchanged_to).to eq('EUR')
      end

      it 'returns the registered amount' do
        expect(response.total_registered).to eq(1.0)
      end

      it 'returns the acquirer approved amount' do
        expect(response.total_acquirer_approved).to eq(1.0)
      end

      it 'returns the payment ID' do
        expect(response.payment_id).to eq('12345678')
      end

      it 'returns the payment method' do
        expect(response.payment_method).to eq(Docdata::Order::PaymentMethod::SOFORT)
      end

      it 'returns the payment status' do
        expect(response.paid?).to be true
        expect(response.refunded?).to be false
        expect(response.charged_back?).to be false
        expect(response.reversed?).to be false
        expect(response.cancelled?).to be false
        expect(response.failed?).to be false
        expect(response.started?).to be false
      end
    end

    context 'with paid Giropay order' do
      let(:xml) { File.read('spec/fixtures/responses/status_success_giropay_paid.xml') }

      it 'returns the authorized amount' do
        expect(response.authorization_amount).to eq(1.0)
      end

      it 'returns the authorized currency' do
        expect(response.authorization_currency).to eq('EUR')
      end

      it 'returns the exchanged to currency' do
        expect(response.exchanged_to).to eq('EUR')
      end

      it 'returns the registered amount' do
        expect(response.total_registered).to eq(1.0)
      end

      it 'returns the acquirer approved amount' do
        expect(response.total_acquirer_approved).to eq(1.0)
      end

      it 'returns the payment ID' do
        expect(response.payment_id).to eq('12345678')
      end

      it 'returns the payment method' do
        expect(response.payment_method).to eq(Docdata::Order::PaymentMethod::GIROPAY)
      end

      it 'returns the payment status' do
        expect(response.paid?).to be true
        expect(response.refunded?).to be false
        expect(response.charged_back?).to be false
        expect(response.reversed?).to be false
        expect(response.cancelled?).to be false
        expect(response.failed?).to be false
        expect(response.started?).to be false
      end
    end

    context 'with order that has no payment' do
      let(:xml) { File.read('spec/fixtures/responses/status_success_without_payment.xml') }

      it 'returns the registered amount' do
        expect(response.total_registered).to eq(1.0)
      end

      it 'returns no payment ID' do
        expect(response.payment_id).to be_nil
      end

      it 'returns no payment method' do
        expect(response.payment_method).to be_nil
      end

      it 'returns the payment status' do
        expect(response.paid?).to be false
        expect(response.refunded?).to be false
        expect(response.charged_back?).to be false
        expect(response.reversed?).to be false
        expect(response.cancelled?).to be false
        expect(response.failed?).to be false
        expect(response.started?).to be true
      end

      it 'returns no consumer details' do
        expect(response.consumer_name).to be_nil
        expect(response.consumer_iban).to be_nil
        expect(response.consumer_bic).to be_nil
      end
    end
  end

  describe 'payment_methods' do
    subject(:response) { Docdata::Order::ListPaymentMethodsResponse.new({}, savon_response) }

    let(:xml) { File.read('spec/fixtures/responses/payment_methods_success.xml') }

    it 'returns an array with payment methods' do
      expect(response.payment_methods).to be_a(Array)
      expect(response.payment_methods.count).to eq(6)
      expect(response.payment_methods.first).to be_a(Docdata::Order::PaymentMethod)
    end

    it 'returns the issuers for iDEAL' do
      ideal = response.payment_methods.find { |method| method.to_s == Docdata::Order::PaymentMethod::IDEAL }
      expect(ideal).to be_a(Docdata::Order::PaymentMethod)
      expect(ideal.issuers).to eq(
        'ABNANL2A' => 'ABN Amro Bank',
        'ASNBNL21' => 'ASN Bank',
        'BUNQNL2A' => 'bunq',
        'FVLBNL22' => 'Van Lanschot Bankiers',
        'HANDNL2A' => 'Handelsbanken',
        'INGBNL2A' => 'ING Bank',
        'KNABNL2H' => 'Knab',
        'KREDBE22' => 'KBC',
        'MOYONL21' => 'Moneyou',
        'RABONL2U' => 'Rabobank',
        'RBRBNL21' => 'RegioBank',
        'SNSBNL2A' => 'SNS Bank',
        'TRIONL2U' => 'Triodos Bank'
      )
    end

    context 'with a single payment method with a single issuer' do
      let(:xml) { File.read('spec/fixtures/responses/payment_methods_success_single.xml') }

      it 'returns an array with the payment method' do
        expect(response.payment_methods.map(&:to_s)).to eq([Docdata::Order::PaymentMethod::IDEAL])
      end

      it 'returns the issuer' do
        expect(response.payment_methods.first.issuers).to eq('INGBNL2A' => 'ING Bank')
      end
    end
  end
end
