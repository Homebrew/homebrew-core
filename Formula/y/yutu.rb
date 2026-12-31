class Yutu < Formula
  desc "CLI, MCP server, and AI agent to automate YouTube workflows"
  homepage "https://yutu.ifor.dev"
  url "https://github.com/eat-pray-ai/yutu/archive/refs/tags/v0.11.3.tar.gz"
  sha256 "5054b7d882cb48a89aaddc7e796eb5aad07d26c0b99c893114ac90d693694ec5"
  license "Apache-2.0"
  head "https://github.com/eat-pray-ai/yutu.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "55460b2f07f9cb769c1473d64275e07690d2a45dbe9f8f792dfb406c32d99d2c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "535fafe929d24cd26e6ec1fb77d347f128db69086dfb065cd36758efce27b6d1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "535fafe929d24cd26e6ec1fb77d347f128db69086dfb065cd36758efce27b6d1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "535fafe929d24cd26e6ec1fb77d347f128db69086dfb065cd36758efce27b6d1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ce02eab960ff434c20951b36af93bcbf062b9cde5971463cd467ab76aff2f259"
    sha256 cellar: :any,                 x86_64_linux:      "61fb14189b3aa71a2f19add88f377b6a98db40631643b3dcaffc7d4b87a910a9"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    mod = "github.com/eat-pray-ai/yutu/cmd"
    target_os = OS.mac? ? "darwin" : "linux"
    ldflags = %W[
      -X #{mod}.Os=#{target_os}
      -X #{mod}.Arch=#{Hardware::CPU.arch}
      -X #{mod}.Version=v#{version}
      -X #{mod}.CommitDate=#{time.iso8601}
      -X #{mod}.Builder=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"yutu", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/yutu version 2>&1")

    assert_match "Error: read client secret: file does not exist", shell_output("#{bin}/yutu auth login 2>&1", 1)
  end
end
