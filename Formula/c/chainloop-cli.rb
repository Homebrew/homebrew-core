class ChainloopCli < Formula
  desc "CLI for interacting with Chainloop"
  homepage "https://docs.chainloop.dev"
  url "https://github.com/chainloop-dev/chainloop/archive/refs/tags/v1.141.1.tar.gz"
  sha256 "0ef1e2e364b97ae5c62e60e5b39daa9ed928dbd965fd36b57b3aadefb5f07c1a"
  license "Apache-2.0"
  head "https://github.com/chainloop-dev/chainloop.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "2da59980c54dd41f2b8789d1a40518845a0e887e6cb3f5380b238adebf016786"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8c0c58d8ee60ef2b3a9c808f30807ac2dfd823fd59bda2f71d89200b44f8717f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8c0c58d8ee60ef2b3a9c808f30807ac2dfd823fd59bda2f71d89200b44f8717f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8c0c58d8ee60ef2b3a9c808f30807ac2dfd823fd59bda2f71d89200b44f8717f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a512c7d44064f9fe94a6a720af21e08b6b8f7053923bf89a28f76efe118ec845"
    sha256 cellar: :any,                 x86_64_linux:      "0d7101ef687624427ab612e9efd75eda91de5d63f68d008606e08236998b1f7a"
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
