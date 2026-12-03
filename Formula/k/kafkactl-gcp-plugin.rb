class KafkactlGcpPlugin < Formula
  desc "GCP Plugin for kafkactl"
  homepage "https://deviceinsight.github.io/kafkactl/"
  url "https://github.com/deviceinsight/kafkactl-plugins/archive/refs/tags/v1.4.0.tar.gz"
  sha256 "e5690f49f4802da75ec7efbc1584ea6ea2d5c0427b9d749cc03d255295679bc5"
  license "Apache-2.0"

  depends_on "go" => :build
  depends_on "kafkactl"

  deny_network_access!

  def fetch
    system "go", "mod", "download", "-C", "gcp"
  end

  def install
    Dir.chdir("gcp") do
      ldflags = %W[
        -X main.Version=v#{version}
        -X main.GitCommit=#{tap.user}
        -X main.BuildTime=#{time.iso8601}
      ]
      system "go", "build", *std_go_args(ldflags:)
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kafkactl-gcp-plugin 2>&1", 1)
    config_file = testpath/".kafkactl.yml"
    config_file.write <<~YAML
      contexts:
          default:
              brokers:
                  - bootstrap.unknown.europe-west1.managedkafka.unknown.cloud.goog:9092
              sasl:
                  enabled: true
                  mechanism: oauth
                  tokenprovider:
                      plugin: gcp
              tls:
                  enabled: true
    YAML

    credentials_file = testpath/"adc.json"
    credentials_file.write <<~JSON
      {"type":"authorized_user","client_id":"id","client_secret":"secret","refresh_token":"token"}
    JSON

    ENV["KAFKA_CTL_PLUGIN_PATHS"] = bin
    ENV["GOOGLE_APPLICATION_CREDENTIALS"] = credentials_file

    kafkactl = formula_opt_bin("kafkactl")/"kafkactl"
    output = shell_output("#{kafkactl} -C #{config_file} get topics -V 2>&1", 1)
    assert_match "kafkactl-gcp-plugin: plugin initialized", output
  end
end
