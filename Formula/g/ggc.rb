class Ggc < Formula
  desc "Modern Git CLI"
  homepage "https://github.com/bmf-san/ggc"
  url "https://github.com/bmf-san/ggc/archive/refs/tags/v8.7.8.tar.gz"
  sha256 "c804d454884aebbb748578d3100c5dc124eb64e15da8355c78478b7e9f43527e"
  license "MIT"
  head "https://github.com/bmf-san/ggc.git", branch: "main"

  bottle do
    manifest_sha256 "a61c6749d76c896ebc52cce49d7029c7ab643cc02ffeb40a1cfe1b07770e9a34"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6f2242d4f29e17e75dc0169b9439689282080279e0336a7a8506342a8ae23b31"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6f2242d4f29e17e75dc0169b9439689282080279e0336a7a8506342a8ae23b31"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6f2242d4f29e17e75dc0169b9439689282080279e0336a7a8506342a8ae23b31"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ba7f27c4ea627878143b73571781fc1640c5a42968120c17a5ac43ab77a39989"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "b4c6ef7ac8d6c0fed86440d3b37189eda837101f69e40dcc5174b5c0b24ab0c2"
  end

  depends_on "go" => :build

  uses_from_macos "vim"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ggc version")
    assert_equal "main", shell_output("#{bin}/ggc config get default.branch").chomp
  end
end
