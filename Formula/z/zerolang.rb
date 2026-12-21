class Zerolang < Formula
  desc "AI-native machine-code development system"
  homepage "https://zerolang.ai/"
  url "https://github.com/vercel-labs/zerolang/archive/refs/tags/v0.14.2.tar.gz"
  sha256 "cab2cde9558552c5b6d9bc395f31b4b4ee8bfe4803a5c3133afd5db8d23f4cc1"
  license "Apache-2.0"
  head "https://github.com/vercel-labs/zerolang.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "0787831610c153ea16359f2edcda1e31f5c9042b5ad4acf49e1ebf71bd79af52"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dfff33a5f8490760def1d513d7bdb79ce0b08dee53785013a3be51966b660bc3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dfff33a5f8490760def1d513d7bdb79ce0b08dee53785013a3be51966b660bc3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "dfff33a5f8490760def1d513d7bdb79ce0b08dee53785013a3be51966b660bc3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "dfff33a5f8490760def1d513d7bdb79ce0b08dee53785013a3be51966b660bc3"
    sha256 cellar: :any,                 x86_64_linux:      "95b0618a377b72f291dc791f44e75555fe27137d0a61e5ffa4e163d5919c0403"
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
