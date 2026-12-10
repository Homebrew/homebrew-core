class Antidote < Formula
  desc "Plugin manager for zsh, inspired by antigen and antibody"
  homepage "https://antidote.sh/"
  url "https://github.com/mattmc3/antidote/archive/refs/tags/v2.4.0.tar.gz"
  sha256 "c35f87c063211ffb4b39de4f152b7846e3df6335aa8f4fe6edd19ea0dae3046b"
  license "MIT"

  bottle do
    manifest_sha256 "bfc3784984db4963380b93f9b787ee9f3743043438181ce21bacb58b5a437716"
    sha256 cellar: :any_skip_relocation, all: "7174d91d2f54fd0a4529f09e60ea53f740c411f64ed5b306746a9fb4b3b73dce"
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
