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
    manifest_sha256 "ed921f44a56bc76ce7a9a17a3821eff7d5b098a5d6241a9971df2899b10e657a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f992925f5f1b861ded6b6f84c0250ed31102ef625ac022a00412082f3d469dad"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f992925f5f1b861ded6b6f84c0250ed31102ef625ac022a00412082f3d469dad"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f992925f5f1b861ded6b6f84c0250ed31102ef625ac022a00412082f3d469dad"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ac89c2f3ecd3d4a5b6b8003e7f980c4ff5bf1cca8eca47e2cbc959c943d2374e"
    sha256 cellar: :any,                 x86_64_linux:      "40d6d7fb0f26dfb7f6fee6f5c7748bc8c691abd7ba7b98cd73bf749521fc735e"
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
