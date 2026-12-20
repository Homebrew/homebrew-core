class Zerolang < Formula
  desc "AI-native machine-code development system"
  homepage "https://zerolang.ai/"
  url "https://github.com/vercel-labs/zerolang/archive/refs/tags/v0.14.0.tar.gz"
  sha256 "b5773dda96f484c353760416e05df59579e05ebb0f4b9c0a5c586e63b7fb1439"
  license "Apache-2.0"
  head "https://github.com/vercel-labs/zerolang.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "5bae4507ef773cbef3fccbdec731522045106456e560e1ea53df54ac676b8238"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "72f6eceef4309e2b60e7bdb0a7b8b87a081c3f1a5137e635294a2f9478901732"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "72f6eceef4309e2b60e7bdb0a7b8b87a081c3f1a5137e635294a2f9478901732"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "72f6eceef4309e2b60e7bdb0a7b8b87a081c3f1a5137e635294a2f9478901732"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "72f6eceef4309e2b60e7bdb0a7b8b87a081c3f1a5137e635294a2f9478901732"
    sha256 cellar: :any,                 x86_64_linux:      "91357148a2a27924ec052529e82f7ddcac302305272685a5eec46c33383f9360"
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
