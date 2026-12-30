class ChainloopCli < Formula
  desc "CLI for interacting with Chainloop"
  homepage "https://docs.chainloop.dev"
  url "https://github.com/chainloop-dev/chainloop/archive/refs/tags/v1.144.1.tar.gz"
  sha256 "2ee0b2b1cfe33cbc3c54436af5c1e32b0c61d02490efd25bc47858ff894b3446"
  license "Apache-2.0"
  head "https://github.com/chainloop-dev/chainloop.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "93791eb508691926545dae112b606dfca6e370d433c1f94b2b57c4f2f88fc9bc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "089d6e84cc9fb52a7381ef38b6e875080461d800a762dc2baea46ac5d6c347c2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "089d6e84cc9fb52a7381ef38b6e875080461d800a762dc2baea46ac5d6c347c2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "089d6e84cc9fb52a7381ef38b6e875080461d800a762dc2baea46ac5d6c347c2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ea0968e4fe2d1871e59651b54b1f796d1fdd7c04edb657f4bc32e969291310f5"
    sha256 cellar: :any,                 x86_64_linux:      "e3adff91a2de3c4ae230c31da8c0990010edcc99612cdf143d6cca1f4c5e647e"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/chainloop-dev/chainloop/app/cli/cmd.Version=#{version}
    ]
    system "go", "build", *std_go_args(ldflags:, output: bin/"chainloop"), "./app/cli"

    generate_completions_from_executable(bin/"chainloop", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/chainloop version 2>&1")

    output = shell_output("#{bin}/chainloop artifact download 2>&1", 1)
    assert_match "chainloop auth login", output
  end
end
