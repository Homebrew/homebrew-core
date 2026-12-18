class Zerolang < Formula
  desc "AI-native machine-code development system"
  homepage "https://zerolang.ai/"
  url "https://github.com/vercel-labs/zerolang/archive/refs/tags/v0.12.0.tar.gz"
  sha256 "8376256182d955f9deec934c83b43ec75016e142813121f33712bf2ab92f3373"
  license "Apache-2.0"
  head "https://github.com/vercel-labs/zerolang.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "85b42d4a26ddbbf7f120f571061dc864678a98864ef33d95c2f37aa9916f942f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e351352bed2ab06dcd4b96e1cae09f947c6c05f5bf44a547ddc7307b6bdb0fc2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "60063d4a31c92fff77c14731b9374bc1ef0523b637da04bcebaf8d347a747916"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "867c3a8ef068fa0860d6cc658a9ece38a8ccee47d4292d5350f51575d88526fa"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:      "913cbe4f52c8917813b02fa1bee325d612d6086983c3fb3b13a44724a699e57e"
    sha256 cellar: :any_skip_relocation, sonoma:            "c07375f38c2871a8ef30df5d868bc8f9178461c30747d7f83b1bc20a1fa8f440"
    sha256 cellar: :any,                 arm64_linux:       "c66fed44abee535dbb20d4b1b45b3bd83b7104afbdb5d5c76d869939112b9281"
    sha256 cellar: :any,                 x86_64_linux:      "9ad8d2ce3afd8b7ee43eb254431fbd455a056abcff17482376d9ad7357b24e88"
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
