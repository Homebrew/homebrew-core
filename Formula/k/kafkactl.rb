class Kafkactl < Formula
  desc "CLI for managing Apache Kafka"
  homepage "https://deviceinsight.github.io/kafkactl/"
  url "https://github.com/deviceinsight/kafkactl/archive/refs/tags/v5.22.0.tar.gz"
  sha256 "3937e7ca40e42435238ae5ec7fb3eb7b7a3e7a2ec8be79305d26b0593962ce25"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/deviceinsight/kafkactl.git", branch: "main"

  bottle do
    manifest_sha256 "01da50684f661a17327a1a70ac6f67ea40390a8bc1d377d0aec88ce9e4d77835"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "61711851afebe757bdf9bc3df4e1bdd2c4120de4909c89e8388e47caac569ef2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "61711851afebe757bdf9bc3df4e1bdd2c4120de4909c89e8388e47caac569ef2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "61711851afebe757bdf9bc3df4e1bdd2c4120de4909c89e8388e47caac569ef2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2a289fb140ac04c1a0157d1eda326684223efa288c4edd388e428b981a2de909"
    sha256 cellar: :any,                 x86_64_linux:      "38327f65be336d907fb12d5ba67474c9efdb99aa58428633f53ac9078b79926b"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/deviceinsight/kafkactl/v5/cmd.Version=v#{version}
      -X github.com/deviceinsight/kafkactl/v5/cmd.GitCommit=#{tap.user}
      -X github.com/deviceinsight/kafkactl/v5/cmd.BuildTime=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"kafkactl", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kafkactl version")

    output = shell_output("#{bin}/kafkactl produce greetings 2>&1", 1)
    assert_match "Failed to open Kafka producer", output
  end
end
