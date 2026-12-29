class Nvimpager < Formula
  desc "Use NeoVim as a pager to view manpages, diffs, etc."
  homepage "https://github.com/lucc/nvimpager"
  url "https://github.com/lucc/nvimpager/archive/refs/tags/v0.15.0.tar.gz"
  sha256 "8d5a4bcd8dc5d4ae5bf66cd22d60470fddb98b4136afb389fad5598bde670160"
  license "BSD-2-Clause"
  head "https://github.com/lucc/nvimpager.git", branch: "main"

  bottle do
    manifest_sha256 "57adc0034e4bd97f09345c8bfbb2d44a145b81c303d97b679f98f93c9af27284"
    sha256 cellar: :any_skip_relocation, all: "20a451d5e8d2e2c5fae14b92aa5ad612120e7d9ecb092e348da98855e1499e3e"
  end

  depends_on "scdoc" => :build
  depends_on "neovim"

  deny_network_access!

  def install
    system "make", "PREFIX=#{prefix}", "install"
  end

  def caveats
    <<~EOS
      To use nvimpager as your default pager, add `export PAGER=nvimpager`
      to your shell configuration.
    EOS
  end

  test do
    (testpath/"test.txt").write <<~EOS
      This is test
    EOS

    assert_match(/This is test/, shell_output("#{bin}/nvimpager test.txt"))
  end
end
