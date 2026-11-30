class TodoTxt < Formula
  desc "Minimal, todo.txt-focused editor"
  homepage "http://todotxt.org/"
  url "https://github.com/todotxt/todo.txt-cli/releases/download/v2.15.0/todo.txt_cli-2.15.0.tar.gz"
  sha256 "f7b5da8e5c43cfc217efd62b874a7ab2a4b4d9db7c3567a1bdb54c807201ece2"
  license "GPL-3.0-only"
  head "https://github.com/todotxt/todo.txt-cli.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "6de7c0623e182365cc269949698020f9a290fed8965f6ffcabaac0e0586097c0"
    sha256 cellar: :any_skip_relocation, all: "6f52d240244868ed5dc0a617d3c61751b6699a33077341a4706fff706d89cd4a"
  end

  def install
    bin.install "todo.sh"
    prefix.install "todo.cfg" # Default config file
    bash_completion.install "todo_completion"
  end

  def caveats
    <<~EOS
      To configure, copy the default config to your HOME and edit it:
        cp -n "#{opt_prefix}/todo.cfg" ~/.todo.cfg
    EOS
  end

  test do
    cp prefix/"todo.cfg", testpath/".todo.cfg"
    inreplace testpath/".todo.cfg", ': ${TODO_DIR:="${HOME:-$USERPROFILE}"}', ": ${TODO_DIR:=\"#{testpath}\"}"
    system bin/"todo.sh", "add", "Hello World!"
    system bin/"todo.sh", "list"
  end
end
