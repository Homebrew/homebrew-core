class Zerolang < Formula
  desc "AI-native machine-code development system"
  homepage "https://zerolang.ai/"
  url "https://github.com/vercel-labs/zerolang/archive/refs/tags/v0.18.2.tar.gz"
  sha256 "908633dd894ff33f8ed8fceba5a5a8af5a8ae5a5c635b261c1f4018767c41754"
  license "Apache-2.0"
  head "https://github.com/vercel-labs/zerolang.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "6074bf7e4204477d54d79bc8f4c3d29571b7bc6a504b03fb0a3e53d77203149b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "610c2a0cc890619bc0f6ff9394c9c33b1be12e384609378e9c25e43b7908a8e6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "610c2a0cc890619bc0f6ff9394c9c33b1be12e384609378e9c25e43b7908a8e6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "610c2a0cc890619bc0f6ff9394c9c33b1be12e384609378e9c25e43b7908a8e6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "610c2a0cc890619bc0f6ff9394c9c33b1be12e384609378e9c25e43b7908a8e6"
    sha256 cellar: :any,                 x86_64_linux:      "82d1783422dd28821d7e241e4bdc2e42980bdc6b16be5fa58189f82f804a19f4"
  end

  depends_on "node"

  deny_network_access!

  def install
    libexec.install "catalog", "package.json", "src"
    # The bundled catalog is rejected as untrusted when the Cellar is group-writable unless set explicitly
    (bin/"zero").write_env_script formula_opt_bin("node")/"node", libexec/"src/cli.ts",
                                  ZERO_CATALOG_DIR: "${ZERO_CATALOG_DIR:-#{libexec}/catalog}"

    # The isolated guest helper that runs leaves only supports Linux
    if OS.linux?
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
