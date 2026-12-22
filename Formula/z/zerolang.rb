class Zerolang < Formula
  desc "AI-native machine-code development system"
  homepage "https://zerolang.ai/"
  url "https://github.com/vercel-labs/zerolang/archive/refs/tags/v0.14.4.tar.gz"
  sha256 "bf329c03ec7e5d6d37f6e6129dc9644002e58074f98913759dd0ac8b68188f56"
  license "Apache-2.0"
  head "https://github.com/vercel-labs/zerolang.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "78005e5cbd2921b725e31de506035c7641e1ac99c1046564517b12cde5706013"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a25e5b0fc1d188b165dc1b2af43cbe0ca0ab496c46154dff043f5e506e490a25"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a25e5b0fc1d188b165dc1b2af43cbe0ca0ab496c46154dff043f5e506e490a25"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a25e5b0fc1d188b165dc1b2af43cbe0ca0ab496c46154dff043f5e506e490a25"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a25e5b0fc1d188b165dc1b2af43cbe0ca0ab496c46154dff043f5e506e490a25"
    sha256 cellar: :any,                 x86_64_linux:      "52ab81da5251598ade3ca454f67c93d26d7cc89e5de5cf99c17110e4c4410747"
  end

  depends_on "node"

  deny_network_access!

  def install
    libexec.install "catalog", "package.json", "src"
    (bin/"zero").write_env_script formula_opt_bin("node")/"node", libexec/"src/cli.ts", {}

    # The isolated guest helper that runs leaves only supports x86-64 Linux
    if OS.linux? && Hardware::CPU.intel?
      system ENV.cc, "-std=c11", "-O2", "-o", "guest-exec", "native/guest-exec.c"
      (libexec/"dist").install "guest-exec"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/zero --version")

    leaf = "31 c0 48 85 f6 74 11 31 d2 0f b6 0c 17 48 01 c8 48 ff c2 48 39 f2 72 f1 c3"
    system bin/"zero", "create", "demo", "--range", "leaf_sum:4096:64", "--leaf", leaf
    system bin/"zero", "edit", "--project", "demo", "--range", "leaf_sum", "--offset", "13",
                       "--expected", "48 01 c8", "--new", "48 01 d0"
    output = JSON.parse(shell_output("#{bin}/zero observe --project demo"))
    assert_equal leaf.sub("48 01 c8", "48 01 d0"), output["bytes_hex"]
    assert_equal "verified", JSON.parse(shell_output("#{bin}/zero receipt --project demo"))["code"]
  end
end
