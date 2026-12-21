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
    manifest_sha256 "30354bf2e5cfefe5bd2c0a06aa21dc4053b42b38a36aaa46cf500a665cd42745"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7a99a168bca990bbcac857a93e7b621f83551fd1aac32aabf10036dce02d69e9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7a99a168bca990bbcac857a93e7b621f83551fd1aac32aabf10036dce02d69e9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7a99a168bca990bbcac857a93e7b621f83551fd1aac32aabf10036dce02d69e9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7a99a168bca990bbcac857a93e7b621f83551fd1aac32aabf10036dce02d69e9"
    sha256 cellar: :any,                 x86_64_linux:      "98becaaad516086359665140493bf05faf7876054cd8dd14cb77ed43240f0ea2"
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
