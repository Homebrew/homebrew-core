class FzfTab < Formula
  desc "Replace zsh completion selection menu with fzf"
  homepage "https://github.com/Aloxaf/fzf-tab"
  url "https://github.com/Aloxaf/fzf-tab/archive/refs/tags/v1.4.0.tar.gz"
  sha256 "7dfc3f2f01909424a2a646a6e95dbb3ee8fd4ab2171fcf706cb55c1c55d70453"
  license "MIT"

  bottle do
    manifest_sha256 "a1d3b8604d576635e28475db3a0bf7651b5c2dcce7074c83e23aaa75728da7a8"
    sha256 cellar: :any_skip_relocation, all: "ed2a22fe381053aaa12721015f9a4d0a95a9e063fca93a9d6aa6fc411c52d185"
  end

  uses_from_macos "zsh"

  deny_network_access!

  def install
    pkgshare.install "fzf-tab.zsh", "lib", "modules"
  end

  def caveats
    <<~EOS
      To activate fzf-tab, add the following to your .zshrc:
        source "#{opt_pkgshare}/fzf-tab.zsh"
    EOS
  end

  test do
    assert_path_exists pkgshare/"fzf-tab.zsh"
    system "zsh", "-c", "source #{pkgshare}/fzf-tab.zsh && (( $+functions[fzf-tab-complete] ))"
  end
end
