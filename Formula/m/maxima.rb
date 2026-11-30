class Maxima < Formula
  desc "Computer algebra system"
  homepage "https://maxima.sourceforge.io/"
  url "https://downloads.sourceforge.net/project/maxima/Maxima-source/5.50.0-source/maxima-5.50.0.tar.gz"
  sha256 "0bc4b5e11fe153ef20b24a3a816b668ece5378cc738fa24ca426b62fd6d8fc37"
  license "GPL-2.0-only"
  revision 4
  compatibility_version 1

  livecheck do
    url :stable
    regex(%r{url=.*?/maxima[._-]v?(\d+(?:\.\d+)+)\.t}i)
  end

  bottle do
    manifest_sha256 "4559085ab42bc2748e429c80942a10135ecb912bfa834df58ab9b68b9e57d89c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1161f56a908b84a34c5d5bdbded21f12b34a9e69c78af82f1fd7f22fb5f6e9ee"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2b89c93ccbe5a6a0b5036e2e43d6f56a961e2fa39f6b61c46e10f48cc9053fb1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a9081e87e84ad98e5d2bb783fa862b70488bb4f33c5cf93edc7b99518976b350"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5540b16a7e6a91b5e8722e02b7f5f3708ae1e5bf738e0433dc38128dafcd319c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "db3b5143c6096e5d84b41c2c7a8e9f20d45591d04f6bef231dd612cb82602e72"
  end

  depends_on "gawk" => :build
  depends_on "texinfo" => :build
  depends_on "gettext"
  depends_on "gnuplot"
  depends_on "rlwrap"
  depends_on "sbcl"

  uses_from_macos "perl" => :build

  on_macos do
    depends_on "gnu-sed" => :build
  end

  deny_network_access!

  def install
    ENV["LANG"] = "C" # per build instructions
    system "./configure", "--enable-gettext",
                          "--enable-sbcl",
                          "--with-emacs-prefix=#{elisp}",
                          "--with-sbcl=#{formula_opt_bin("sbcl")}/sbcl",
                          *std_configure_args
    system "make"
    system "make", "install"
  end

  test do
    system bin/"maxima", "--batch-string=run_testsuite(); quit();"
  end
end
