class Naabu < Formula
  desc "Fast port scanner"
  homepage "https://docs.projectdiscovery.io/tools/naabu/overview"
  url "https://github.com/projectdiscovery/naabu/archive/refs/tags/v2.8.0.tar.gz"
  sha256 "8cb095524a70f4d53ec9446aa240725e203b5a295f378952a4ab52a86adf5a4f"
  license "MIT"
  head "https://github.com/projectdiscovery/naabu.git", branch: "dev"

  bottle do
    manifest_sha256 "349bffcbc6e038b4500c49d77abde3a9ebdf3deaaddb6d6c80e533b68349d050"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "531915f166350f04cb16ee16350a1954556c05c25d6ef1e7e764a647a4ba59bf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e72af13df4ab310f80c7ba20bcf84236dd3c5d10c3b8823a644b23d66e1846b8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "39401cb43789d8b20eb3285c54eec4230a84cda90909586dbd28039e816672b6"
    sha256 cellar: :any,                 arm64_linux:       "8fe349a0a499967465e49e043f54ec074e130113f0a6c232977a279321b44195"
    sha256 cellar: :any,                 x86_64_linux:      "3b2b09eeecc945d2cb9ba95548897a0aaf9667ec86e043fe2d4257387cbf2e7a"
  end

  depends_on "go" => :build

  uses_from_macos "libpcap"

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?

    system "go", "build", *std_go_args, "./cmd/naabu"
  end

  test do
    assert_match "brew.sh:443", shell_output("#{bin}/naabu -host brew.sh -p 443")

    assert_match version.to_s, shell_output("#{bin}/naabu --version 2>&1")
  end
end
