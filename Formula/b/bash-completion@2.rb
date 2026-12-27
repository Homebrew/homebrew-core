class BashCompletionAT2 < Formula
  desc "Programmable completion for Bash 4.2+"
  homepage "https://github.com/scop/bash-completion"
  url "https://github.com/scop/bash-completion/releases/download/2.19.0/bash-completion-2.19.0.tar.xz"
  sha256 "2cd4103fedb5ab801d5dcee45fecc894a5452a76c9d4986039692b2f8899829f"
  license "GPL-2.0-or-later"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "2732c51868e93551682e95ffe708e122abcba01c9e036000b1811e79cf539492"
    sha256 cellar: :any_skip_relocation, all: "95c711a655471245bda97630c670fa5311aa8be6ced0b808cc509687f0f0ba2b"
  end

  head do
    url "https://github.com/scop/bash-completion.git", branch: "main"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
  end

  on_macos do
    depends_on "bash"
  end

  # Allow all bottle to work on macOS without `readlink -f` (12.3+) or `realpath` (13+)
  on_big_sur :or_older do
    depends_on "coreutils"
  end

  conflicts_with "bash-completion", because: "each are different versions of the same formula"

  deny_network_access!

  def install
    # Automatically read Homebrew's existing v1 completions
    inreplace "bash_completion", "(/etc/bash_completion.d)", "(#{etc}/bash_completion.d)"

    system "autoreconf", "--force", "--install", "--verbose" if build.head?
    system "./configure", *std_configure_args
    ENV.deparallelize
    system "make", "install"
  end

  def caveats
    <<~EOS
      Add the following line to your ~/.bash_profile:
        [[ -r "#{etc}/profile.d/bash_completion.sh" ]] && . "#{etc}/profile.d/bash_completion.sh"
    EOS
  end

  test do
    system "test", "-f", "#{share}/bash-completion/bash_completion"
  end
end
