class Mcpsnoop < Formula
  desc "Transparent proxy and TUI for debugging MCP traffic"
  homepage "https://github.com/kerlenton/mcpsnoop"
  url "https://github.com/kerlenton/mcpsnoop/archive/refs/tags/v0.29.0.tar.gz"
  sha256 "1ef9840973ff97b87dd2e5803b8f99017452475a2d06f1e17887a3f8b82566fc"
  license "MIT"
  head "https://github.com/kerlenton/mcpsnoop.git", branch: "main"

  bottle do
    manifest_sha256 "69e85711bfc3d383b78a2f68b0394e764b9f8646146caa322c20af5fe7aee380"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a1ca9bec3f7ed0e96022301ae6da82349a6f8cdb934c8dee896fc30e427d2a55"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a1ca9bec3f7ed0e96022301ae6da82349a6f8cdb934c8dee896fc30e427d2a55"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a1ca9bec3f7ed0e96022301ae6da82349a6f8cdb934c8dee896fc30e427d2a55"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6b3517e15ac3607d87c723f4b1c693372bb384c6730c4d935ec3d883281b8135"
    sha256 cellar: :any,                 x86_64_linux:      "9e360190bb77e16cbb636b69a03df272a30353da6732118867593485cf19c44c"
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
