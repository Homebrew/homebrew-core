class Antidote < Formula
  desc "Plugin manager for zsh, inspired by antigen and antibody"
  homepage "https://antidote.sh/"
  url "https://github.com/mattmc3/antidote/archive/refs/tags/v2.4.0.tar.gz"
  sha256 "c35f87c063211ffb4b39de4f152b7846e3df6335aa8f4fe6edd19ea0dae3046b"
  license "MIT"

  bottle do
    manifest_sha256 "7a429d104170b1469e3d1374cb4c38dd2d5c530584512972632933d80487a718"
    sha256 cellar: :any_skip_relocation, all: "6b13194def1ceea882359e1d9783839a23bbae4f024f8f776d8b972c6ff6ec96"
  end

  uses_from_macos "zsh"

  # `test do` block clones a plugin from GitHub
  allow_network_access! :test

  def install
    pkgshare.install "antidote"
    pkgshare.install "antidote.zsh"
    pkgshare.install "functions"
    man.install "man/man1"
  end

  def caveats
    <<~EOS
      To activate antidote, add the following to your ~/.zshrc:
        source #{opt_pkgshare}/antidote.zsh
    EOS
  end

  test do
    (testpath/".zshrc").write <<~SHELL
      export GIT_TERMINAL_PROMPT=0
      export ANTIDOTE_HOME=~/.zplugins
      source #{pkgshare}/antidote.zsh
    SHELL

    system "zsh", "--login", "-i", "-c", "antidote install rupa/z"
    assert_equal (testpath/".zsh_plugins.txt").read, "rupa/z\n"
    assert_path_exists testpath/".zplugins/github.com/rupa/z/z.sh"
  end
end
