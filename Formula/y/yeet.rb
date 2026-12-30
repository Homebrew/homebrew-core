class Yeet < Formula
  desc "Packaging tool that lets you declare build instructions in JavaScript"
  homepage "https://github.com/TecharoHQ/yeet"
  url "https://github.com/TecharoHQ/yeet/archive/refs/tags/v0.15.0.tar.gz"
  sha256 "2d411cdae1dbf44ab851e2c7d3a94fd53ba1b8c8bec24696ba08f31a72aa30ca"
  license "MIT"
  head "https://github.com/TecharoHQ/yeet.git", branch: "main"

  bottle do
    manifest_sha256 "e45b730f520a69eab2dcb65d5c0ef98033e498aa42ba4aa57c1dd2824738f54f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "269010542555aee142c669a8230051b845a6b39b8fecece0f5676e138e84a19c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "269010542555aee142c669a8230051b845a6b39b8fecece0f5676e138e84a19c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "269010542555aee142c669a8230051b845a6b39b8fecece0f5676e138e84a19c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "33dd98476ff9203f53e7775a5b6140458183f79236a2c8c1e2764e1c6a97ed71"
    sha256 cellar: :any,                 x86_64_linux:      "7dfe7f06cea20eb53ee17b01b83461e30173b44fad6c8a242ee2263fc28bd428"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X github.com/TecharoHQ/yeet.Version=#{version}]
    system "go", "build", *std_go_args(ldflags:), "./cmd/yeet"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/yeet -version")

    output = "open yeetfile.js: no such file or directory"
    assert_match output, shell_output("#{bin}/yeet 2>&1", 1)
  end
end
