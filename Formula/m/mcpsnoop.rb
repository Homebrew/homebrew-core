class Mcpsnoop < Formula
  desc "Transparent proxy and TUI for debugging MCP traffic"
  homepage "https://github.com/kerlenton/mcpsnoop"
  url "https://github.com/kerlenton/mcpsnoop/archive/refs/tags/v0.32.0.tar.gz"
  sha256 "7819cb7d4efb3cf2a95cf715dd760d4d425af42e267c944657dcf46809401cff"
  license "MIT"
  head "https://github.com/kerlenton/mcpsnoop.git", branch: "main"

  bottle do
    manifest_sha256 "a37947c7d73b8617a376a3428b72e5c71fe98aec1cc8602d974955fb4ee48f4e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ddf231ca4c8763ea21aa8e70cc58e25749452639d016763e26a029b19143492c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ddf231ca4c8763ea21aa8e70cc58e25749452639d016763e26a029b19143492c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ddf231ca4c8763ea21aa8e70cc58e25749452639d016763e26a029b19143492c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "eac91f21cedda955c57e54a4f1a8ee6d25ea78d50786ed5888c527c2f83bc0c7"
    sha256 cellar: :any,                 x86_64_linux:      "a82d075669e8e65d9e226db4b8482caf829e7ddef1ac70098ecd688e7852269d"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}"), "./cmd/mcpsnoop"
    generate_completions_from_executable(bin/"mcpsnoop", "completion")
  end

  test do
    ENV["MCPSNOOP_HOME"] = testpath
    assert_match version.to_s, shell_output("#{bin}/mcpsnoop version")

    # Wrap a trivial "server" so the shim writes a real session, then check it.
    system bin/"mcpsnoop", "--label", "brewtest", "--", "true"
    assert_match "brewtest", shell_output("#{bin}/mcpsnoop export -T text")
  end
end
