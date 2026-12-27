class Zerolang < Formula
  desc "AI-native machine-code development system"
  homepage "https://zerolang.ai/"
  url "https://github.com/vercel-labs/zerolang/archive/refs/tags/v0.19.0.tar.gz"
  sha256 "e49418ed373235c92e1defd01fe4b42ca5f74005c19114ae00eb1166ad47446d"
  license "Apache-2.0"
  head "https://github.com/vercel-labs/zerolang.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "72d59f9fdcb7cb32577bd203935bf653ed8cd11a704eb9b9026ef146ceed4d3d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "23c6bc11ccefbb50cd09551cfce5af079ea2fb60f41c2d55f3bbf904095e9483"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "23c6bc11ccefbb50cd09551cfce5af079ea2fb60f41c2d55f3bbf904095e9483"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "23c6bc11ccefbb50cd09551cfce5af079ea2fb60f41c2d55f3bbf904095e9483"
    sha256 cellar: :any,                 arm64_linux:       "d2cff87b5671a0124d2fbd6f8bfa887851519388ffa8daf7fd4f64035fe6eb9f"
    sha256 cellar: :any,                 x86_64_linux:      "5a036bcca4c1676b52d266c73cc9ae6b46dd4551b262a4f1f0eb117c8ee8908c"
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
