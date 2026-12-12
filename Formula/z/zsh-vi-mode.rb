class ZshViMode < Formula
  desc "Better and friendly vi(vim) mode plugin for ZSH"
  homepage "https://github.com/jeffreytse/zsh-vi-mode"
  url "https://github.com/jeffreytse/zsh-vi-mode/archive/refs/tags/v0.13.0.tar.gz"
  sha256 "b66787c1a7e96088e3fc6cfd78016841cef84304fba2a98feee2a2fc9f268f00"
  license "MIT"
  head "https://github.com/jeffreytse/zsh-vi-mode.git", branch: "master"

  bottle do
    manifest_sha256 "bd3800c0341db59520080ad4a394cb80f8e9f52020571ac78f1170279f8253f5"
    sha256 cellar: :any_skip_relocation, all: "d699b8b0cf6ef067f604aa448b7c6dc44a6a07462e01f80f673c35fb25f85b54"
  end

  uses_from_macos "zsh"

  deny_network_access!

  def install
    pkgshare.install "zsh-vi-mode.zsh"
    pkgshare.install "zsh-vi-mode.plugin.zsh"
  end

  def caveats
    <<~EOS
      To activate the zsh vi mode, add the following line to your .zshrc:
        source #{opt_pkgshare}/zsh-vi-mode.plugin.zsh
    EOS
  end

  test do
    assert_match "zsh-vi-mode",
      shell_output("zsh -c '. #{pkgshare}/zsh-vi-mode.plugin.zsh && zvm_version'")
  end
end
