class Zerolang < Formula
  desc "AI-native machine-code development system"
  homepage "https://zerolang.ai/"
  url "https://github.com/vercel-labs/zerolang/archive/refs/tags/v0.14.3.tar.gz"
  sha256 "ded1355c062715cb4a8c3cde2c82e5bc28a90181ec045adf65b9726fed22e1ec"
  license "Apache-2.0"
  head "https://github.com/vercel-labs/zerolang.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "7b236170ecfd58836ef7d48d7ce5c0f50ba0352c405f623886468b2ce87ffcc1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bc49eac075d3e7e21c5ba3ff6527c19ad721cd57f1bc26094fff50e85714e298"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bc49eac075d3e7e21c5ba3ff6527c19ad721cd57f1bc26094fff50e85714e298"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bc49eac075d3e7e21c5ba3ff6527c19ad721cd57f1bc26094fff50e85714e298"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "bc49eac075d3e7e21c5ba3ff6527c19ad721cd57f1bc26094fff50e85714e298"
    sha256 cellar: :any,                 x86_64_linux:      "828ee9e5be97e798ff8fed8f7ddc8e03bc2e2f32ae46efaf4d8527abf407e3dc"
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
