class Zerolang < Formula
  desc "AI-native machine-code development system"
  homepage "https://zerolang.ai/"
  url "https://github.com/vercel-labs/zerolang/archive/refs/tags/v0.13.0.tar.gz"
  sha256 "892aeb43d19f473735b62c04618c31641a50d5897ef9a41d8cdca69b4c1395d2"
  license "Apache-2.0"
  head "https://github.com/vercel-labs/zerolang.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "cfbb21be490c26f5acc7b670b7255ceda797664617fa2f262f37543ad9aee2d1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "81dbfecea68efa5ef44705f7c81c69c114f6ca729bec335977cb1773e52953c1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "81dbfecea68efa5ef44705f7c81c69c114f6ca729bec335977cb1773e52953c1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "81dbfecea68efa5ef44705f7c81c69c114f6ca729bec335977cb1773e52953c1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "81dbfecea68efa5ef44705f7c81c69c114f6ca729bec335977cb1773e52953c1"
    sha256 cellar: :any,                 x86_64_linux:      "04ce382b2b0031c9eb5a63d8fe2b2aabd414d90b9c9ef675dc58eb3b9f9fa991"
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
