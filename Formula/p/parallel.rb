class Parallel < Formula
  desc "Shell command parallelization utility"
  homepage "https://savannah.gnu.org/projects/parallel/"
  url "https://ftpmirror.gnu.org/parallel/parallel-20261122.tar.bz2"
  mirror "https://ftp.gnu.org/gnu/parallel/parallel-20261122.tar.bz2"
  sha256 "95d3f68a482561c68fbc1a136b7e10098b7068493451b53380b322388403aa6f"
  license "GPL-3.0-or-later"
  version_scheme 1
  head "https://git.savannah.gnu.org/git/parallel.git", branch: "master"

  livecheck do
    url :homepage
    regex(/GNU Parallel v?(\d{6,8}).*? released/i)
  end

  bottle do
    manifest_sha256 "da25f3081d779c4dcee54ca1dfb768dd940a0b6804169d030d6789071d142b1d"
    sha256 cellar: :any_skip_relocation, all: "225c44427b24ac8ae6d3b6f2964fa5f84e277a3b7fd868a0024b8f9a28388ec5"
  end

  conflicts_with "moreutils", because: "both install a `parallel` executable"

  deny_network_access!

  def install
    ENV.append_path "PATH", bin

    system "./configure", "--prefix=#{prefix}"
    system "make", "install"
    bash_completion.install share/"bash-completion/completions/parallel"
  end

  def caveats
    <<~EOS
      To use the --csv option, the Perl Text::CSV module has to be installed.
      You can install it via:
        perl -MCPAN -e'install Text::CSV'
    EOS
  end

  test do
    assert_equal "test\ntest\n",
                 shell_output("#{bin}/parallel --will-cite echo ::: test test")
  end
end
