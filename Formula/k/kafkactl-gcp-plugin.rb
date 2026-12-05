class KafkactlGcpPlugin < Formula
  desc "GCP Plugin for kafkactl"
  homepage "https://deviceinsight.github.io/kafkactl/"
  url "https://github.com/deviceinsight/kafkactl-plugins/archive/refs/tags/v1.4.0.tar.gz"
  sha256 "e5690f49f4802da75ec7efbc1584ea6ea2d5c0427b9d749cc03d255295679bc5"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "4b023c5e6477b7cf0babf204c9d5bc501645153adae9dac5242979932055b9e2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e3dcbf39d96bfa8925a752517edb1a95b09b2290b7e05196d273cc339d7ff279"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e3dcbf39d96bfa8925a752517edb1a95b09b2290b7e05196d273cc339d7ff279"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e3dcbf39d96bfa8925a752517edb1a95b09b2290b7e05196d273cc339d7ff279"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c0d2754b2bc3c907ec9d1db8b75aad83c8888ebf6aea580f82b11d2de5c132e3"
    sha256 cellar: :any,                 x86_64_linux:      "811b57b992fb6c40e679f303878615ab6577be7feb0bcc5cc18c97a0da3d75d8"
  end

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
