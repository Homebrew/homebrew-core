class KafkactlAwsPlugin < Formula
  desc "AWS Plugin for kafkactl"
  homepage "https://deviceinsight.github.io/kafkactl/"
  url "https://github.com/deviceinsight/kafkactl-plugins/archive/refs/tags/v1.4.0.tar.gz"
  sha256 "e5690f49f4802da75ec7efbc1584ea6ea2d5c0427b9d749cc03d255295679bc5"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "85a64e12d450171bb0e73184cd80ef95a21668a45af68d99eaec52055df0484f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "88991c3250be198ff0ec35da518ff45c6dae53885269725ed51813716f130b90"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "88991c3250be198ff0ec35da518ff45c6dae53885269725ed51813716f130b90"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "88991c3250be198ff0ec35da518ff45c6dae53885269725ed51813716f130b90"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "56b7a011d5f82c825840bcc397fb1cad486e9a3a359b319dd68369012beb9047"
    sha256 cellar: :any,                 x86_64_linux:      "76bc5ae69c3931475f1bbc66ad167ecfbef504aaa2540a83cbc999fd23890190"
  end

  depends_on "go" => :build
  depends_on "kafkactl"

  deny_network_access!

  def fetch
    system "go", "mod", "download", "-C", "aws"
  end

  def install
    cd "aws" do
      ldflags = %W[
        -X main.Version=v#{version}
        -X main.GitCommit=#{tap.user}
        -X main.BuildTime=#{time.iso8601}
      ]
      system "go", "build", *std_go_args(ldflags:)
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kafkactl-aws-plugin 2>&1", 1)
    config_file = testpath/".kafkactl.yml"
    config_file.write <<~YAML
      contexts:
          default:
              brokers:
                  - unknown-cluster.kafka.eu-west-1.amazonaws.com:9098
              sasl:
                  enabled: true
                  mechanism: oauth
                  tokenprovider:
                      plugin: aws
              tls:
                  enabled: true
    YAML

    ENV["KAFKA_CTL_PLUGIN_PATHS"] = bin

    kafkactl = formula_opt_bin("kafkactl")/"kafkactl"
    output = shell_output("#{kafkactl} -C #{config_file} get topics -V 2>&1", 1)
    assert_match "kafkactl-aws-plugin: plugin initialized", output
  end
end
