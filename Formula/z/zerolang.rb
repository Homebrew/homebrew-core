class Zerolang < Formula
  desc "AI-native machine-code development system"
  homepage "https://zerolang.ai/"
  url "https://github.com/vercel-labs/zerolang/archive/refs/tags/v0.15.0.tar.gz"
  sha256 "4ccf82115ad254db41fb2bf1eb8e452f00d48706f7aaaeff0ca3df2432ecf52f"
  license "Apache-2.0"
  head "https://github.com/vercel-labs/zerolang.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "dc2415ec69b1fddd18ec63f8059d878f968017e9f8203c2bad6a445f0be52bd8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d6adcfa0ba49ddc8a451ddefc633f0b45cad6e5ed6b29f1e721db1d9cf9a6469"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d6adcfa0ba49ddc8a451ddefc633f0b45cad6e5ed6b29f1e721db1d9cf9a6469"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d6adcfa0ba49ddc8a451ddefc633f0b45cad6e5ed6b29f1e721db1d9cf9a6469"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d6adcfa0ba49ddc8a451ddefc633f0b45cad6e5ed6b29f1e721db1d9cf9a6469"
    sha256 cellar: :any,                 x86_64_linux:      "ff59689f2ddd6a294540ab6449d1a2d51cc3c2ec1a120290a8c61ecf9b861d81"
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
