class Zerolang < Formula
  desc "AI-native machine-code development system"
  homepage "https://zerolang.ai/"
  url "https://github.com/vercel-labs/zerolang/archive/refs/tags/v0.20.0.tar.gz"
  sha256 "c7ecf9ff9b8f9f0ab4702ba2b31dcab5936beda79c32faa21660f828a441ff94"
  license "Apache-2.0"
  head "https://github.com/vercel-labs/zerolang.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "b9e724a20e5687e8a69486172d3deb66dd752895bd28ea97d2585c150f94f3ce"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4422e416f000c3459db282fb0a0e36a663da164be3567f1dff755dde88989a8f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4422e416f000c3459db282fb0a0e36a663da164be3567f1dff755dde88989a8f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4422e416f000c3459db282fb0a0e36a663da164be3567f1dff755dde88989a8f"
    sha256 cellar: :any,                 arm64_linux:       "f32f7cc8995d49ee14f2c1bfc867800af0f99e3a368a32c33ecc7a8aa9dccf9d"
    sha256 cellar: :any,                 x86_64_linux:      "7031ed158638951fa6674bb895be568fe51b683ab7312b2f40efa0590e1cbb3b"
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
