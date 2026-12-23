class Zerolang < Formula
  desc "AI-native machine-code development system"
  homepage "https://zerolang.ai/"
  url "https://github.com/vercel-labs/zerolang/archive/refs/tags/v0.16.0.tar.gz"
  sha256 "03625fe2bb9d4598fe6623a53c226e967a3219691618c22bf98d92985e9185d0"
  license "Apache-2.0"
  head "https://github.com/vercel-labs/zerolang.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "6ee2b5a8c16c736f94f6d31d1ede69e1ad28c77412a06ca64d90a46a4a0d0df6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fbba4f6f1ec5a2beaac3810748e924ffb161303b283b1a92f7a66413cf8fa78d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fbba4f6f1ec5a2beaac3810748e924ffb161303b283b1a92f7a66413cf8fa78d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fbba4f6f1ec5a2beaac3810748e924ffb161303b283b1a92f7a66413cf8fa78d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fbba4f6f1ec5a2beaac3810748e924ffb161303b283b1a92f7a66413cf8fa78d"
    sha256 cellar: :any,                 x86_64_linux:      "d6091327fc17b3dd28014bed78fcaa6299feca1be8fea64ec23d4e623f2fb011"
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
