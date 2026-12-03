class ChainloopCli < Formula
  desc "CLI for interacting with Chainloop"
  homepage "https://docs.chainloop.dev"
  url "https://github.com/chainloop-dev/chainloop/archive/refs/tags/v1.140.0.tar.gz"
  sha256 "ad0dbc4ee9f7ff365d8bf34658191fd722032d8148839f02a8ae4bde4988846f"
  license "Apache-2.0"
  head "https://github.com/chainloop-dev/chainloop.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "ed2f90d03783d095211e407e4d4d54c1a8ebb804a26baad2731e7d2af0ad418d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "600e0eb7c6ef7ab012ef3b80bb35bb9046e79305aced6eaf971c1acae9f9adac"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "600e0eb7c6ef7ab012ef3b80bb35bb9046e79305aced6eaf971c1acae9f9adac"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "600e0eb7c6ef7ab012ef3b80bb35bb9046e79305aced6eaf971c1acae9f9adac"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7e76320565ed21e4259bf21e6374afc98bd994217be005797d9b3e7fcbfedfd3"
    sha256 cellar: :any,                 x86_64_linux:      "f30f7102f72407983668c01fecad977c41ba33bf8fbba47b08137ae7fcd1b302"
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
