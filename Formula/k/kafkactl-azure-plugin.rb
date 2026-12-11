class KafkactlAzurePlugin < Formula
  desc "Azure Plugin for kafkactl"
  homepage "https://deviceinsight.github.io/kafkactl/"
  url "https://github.com/deviceinsight/kafkactl-plugins/archive/refs/tags/v1.4.0.tar.gz"
  sha256 "e5690f49f4802da75ec7efbc1584ea6ea2d5c0427b9d749cc03d255295679bc5"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "80e33b272d83db70598d34a156120d542491794b0080979ca536250393f14e54"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6d52c0d03b4101bf65af7cb7047000c4a2786b6649b6438233331c9970a2bd75"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6d52c0d03b4101bf65af7cb7047000c4a2786b6649b6438233331c9970a2bd75"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6d52c0d03b4101bf65af7cb7047000c4a2786b6649b6438233331c9970a2bd75"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ae7fdc0f858d47750949aaa1a1e62c2634f875ea1a7aac90175ba651a4fa9c42"
    sha256 cellar: :any,                 x86_64_linux:      "d2c155d0e7af0eeba45d8e38516420aab4b2e486a0d11820845404995b9092e8"
  end

  depends_on "go" => :build
  depends_on "kafkactl"

  deny_network_access!

  def fetch
    system "go", "mod", "download", "-C", "azure"
  end

  def install
    Dir.chdir("azure") do
      ldflags = %W[
        -X main.Version=v#{version}
        -X main.GitCommit=#{tap.user}
        -X main.BuildTime=#{time.iso8601}
      ]
      system "go", "build", *std_go_args(ldflags:)
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kafkactl-azure-plugin 2>&1", 1)
    config_file = testpath/".kafkactl.yml"
    config_file.write <<~YAML
      contexts:
          default:
              brokers:
                  - unknown-namespace.servicebus.windows.net:9093
              sasl:
                  enabled: true
                  mechanism: oauth
                  tokenprovider:
                      plugin: azure
              tls:
                  enabled: true
    YAML

    ENV["KAFKA_CTL_PLUGIN_PATHS"] = bin

    kafkactl = formula_opt_bin("kafkactl")/"kafkactl"
    output = shell_output("#{kafkactl} -C #{config_file} get topics -V 2>&1", 1)
    assert_match "kafkactl-azure-plugin: plugin initialized", output
  end
end
