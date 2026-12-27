class Cloudquery < Formula
  desc "Data movement tool to sync data from any source to any destination"
  homepage "https://www.cloudquery.io"
  url "https://github.com/cloudquery/cloudquery/archive/refs/tags/cli-v6.52.1.tar.gz"
  sha256 "13fc1c37a0c7483ee15390c704377a05d0bcf9f7719586be599f741c00d71dc8"
  license "MPL-2.0"
  head "https://github.com/cloudquery/cloudquery.git", branch: "main"

  livecheck do
    url :stable
    regex(/^cli-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "cd5ad00d94dd89afd3620ce7a176277d7185b9e44b39e4e9eb3956a34c3c1898"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c1d4233e8132d8834d47dbb1e37fe92ae9bcfcf503cf650ff9f9bb15e1efbea4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c1d4233e8132d8834d47dbb1e37fe92ae9bcfcf503cf650ff9f9bb15e1efbea4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c1d4233e8132d8834d47dbb1e37fe92ae9bcfcf503cf650ff9f9bb15e1efbea4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5f94dca7ae637a6ee2e6c59aabdd3e2d9700f08302177c45897d86bb27793cdf"
    sha256 cellar: :any,                 x86_64_linux:      "80e22e07a2c2647cb946f825a0ad7247b08075a6f750f398ed932a75936fc030"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download", "-C", "cli"
  end

  def install
    cd "cli" do
      ldflags = "-X github.com/cloudquery/cloudquery/cli/v6/cmd.Version=#{version}"
      system "go", "build", *std_go_args(ldflags:)
    end
    generate_completions_from_executable(bin/"cloudquery", shell_parameter_format: :cobra)
  end

  test do
    system bin/"cloudquery", "init", "--source", "aws", "--destination", "bigquery"

    assert_path_exists testpath/"cloudquery.log"
    assert_match <<~YAML, (testpath/"aws_to_bigquery.yaml").read
      kind: source
      spec:
        # Source spec section
        name: aws
        path: cloudquery/aws
    YAML

    assert_match version.to_s, shell_output("#{bin}/cloudquery --version")
  end
end
