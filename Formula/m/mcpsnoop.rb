class Mcpsnoop < Formula
  desc "Transparent proxy and TUI for debugging MCP traffic"
  homepage "https://github.com/kerlenton/mcpsnoop"
  url "https://github.com/kerlenton/mcpsnoop/archive/refs/tags/v0.31.0.tar.gz"
  sha256 "5e1f480ed9b333152e381edc4e38aa2ef4fc06f6087716a9c8012c842f956d8f"
  license "MIT"
  head "https://github.com/kerlenton/mcpsnoop.git", branch: "main"

  bottle do
    manifest_sha256 "6dac89bd4ce2b3bef8e5d18ec258701248efea8170257a93a8ad1c6415210ad1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9ae4de467e597ce8d4a0794205e9a3b80cf280129eaf7cfae7a138a98ba56f6d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9ae4de467e597ce8d4a0794205e9a3b80cf280129eaf7cfae7a138a98ba56f6d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9ae4de467e597ce8d4a0794205e9a3b80cf280129eaf7cfae7a138a98ba56f6d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8e8bcdce1d25a06cc2bbf308dbc9d1aae310289075f2306753622f0184b91f7c"
    sha256 cellar: :any,                 x86_64_linux:      "44e87e20fc78721f30c3e34ff1d2b5939d484353f78254ccca41a1321631821f"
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
