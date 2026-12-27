# frozen_string_literal: true

RSpec.describe Dor::Services::Client do
  it 'has a version number' do
    expect(Dor::Services::Client::VERSION).not_to be_nil
  end

  context 'when configured' do
    before do
      described_class.configure(url: 'https://dor-services.example.com', token: '123')
    end

    describe '.object' do
      let(:object_identifier) { 'druid:123' }

      context 'with a nil object_identifier value' do
        let(:object_identifier) { nil }

        it 'raises an ArgumentError' do
          expect { described_class.object(object_identifier) }.to raise_error(ArgumentError)
        end
      end

      it 'returns an instance of Client::Object' do
        expect(described_class.object(object_identifier)).to be_instance_of Dor::Services::Client::Object
      end

      it 'warns about a missing druid: prefix without changing the identifier' do
        bare_id = 'br066nb5118'
        expect { described_class.object(bare_id) }.to output(/druid:/).to_stderr
        expect(described_class.object(bare_id).object_identifier).to eq bare_id
      end

      it 'accepts a namespaced identifier without warning' do
        expect { described_class.object('druid:br066nb5118') }.not_to output.to_stderr
      end

      it 'still rejects non-string identifiers' do
        expect { described_class.object(123) }.to raise_error(ArgumentError, /identifier string/)
      end

      it 'returns the memoized instance when called again' do
        expect(described_class.object(object_identifier)).to eq described_class.object(object_identifier)
      end

      it 'refreshes the memoized instance when called with a different identifier' do
        expect(described_class.object(object_identifier)).not_to eq described_class.object('druid:1234')
      end
    end

    describe '.objects' do
      it 'returns an instance of Client::Objects' do
        expect(described_class.objects).to be_instance_of Dor::Services::Client::Objects
      end

      it 'returns the memoized instance when called again' do
        expect(described_class.objects).to eq described_class.objects
      end
    end

    describe '.virtual_objects' do
      it 'returns an instance of Client::VirtualObjects' do
        expect(described_class.virtual_objects).to be_instance_of Dor::Services::Client::VirtualObjects
      end

      it 'returns the memoized instance when called again' do
        expect(described_class.virtual_objects).to eq described_class.virtual_objects
      end
    end

    describe '.workflows' do
      it 'returns an instance of Client::Workflows' do
        expect(described_class.workflows).to be_instance_of Dor::Services::Client::Workflows
      end

      it 'returns the memoized instance when called again' do
        expect(described_class.workflows).to eq described_class.workflows
      end
    end

    describe '.background_job_results' do
      it 'returns an instance of Client::BackgroundJobResults' do
        expect(described_class.background_job_results).to be_instance_of Dor::Services::Client::BackgroundJobResults
      end

      it 'returns the memoized instance when called again' do
        expect(described_class.background_job_results).to eq described_class.background_job_results
      end
    end

    describe '.event_types' do
      it 'returns an instance of Client::EventTypes' do
        expect(described_class.event_types).to be_instance_of Dor::Services::Client::EventTypes
      end

      it 'returns the memoized instance when called again' do
        expect(described_class.event_types).to eq described_class.event_types
      end
    end

    describe '.administrative_tags' do
      subject { described_class.administrative_tags }

      it { is_expected.to be_instance_of Dor::Services::Client::AdministrativeTagSearch }

      it 'returns the memoized instance when called again' do
        expect(described_class.administrative_tags).to eq described_class.administrative_tags
      end
    end
  end

  describe '#configure' do
    subject(:client) { described_class.configure(url: 'https://dor-services.example.com', token: '123') }

    it 'returns Client class' do
      expect(client).to eq described_class
    end
  end

  describe '#build_connection' do
    subject(:client) { described_class.configure(url: 'https://dor-services.example.com', token: '123', enable_get_retries: true) }

    it 'sets the token on the connection using the default authorization header' do
      expect(client.instance.send(:build_connection).headers).to include(
        described_class::TOKEN_HEADER => 'Bearer 123',
        'User-Agent' => /dor-services-client \d+\.\d+\.\d+/
      )
    end

    it 'does not enable retries' do
      expect(client.instance.send(:build_connection).builder.handlers).not_to include(Faraday::Retry::Middleware)
    end

    context 'when with retries' do
      it 'enables retries' do
        expect(client.instance.send(:build_connection, with_retries: true).builder.handlers).to include(Faraday::Retry::Middleware)
      end
    end
  end
end
