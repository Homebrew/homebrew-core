class Maxima < Formula
  desc "Computer algebra system"
  homepage "https://maxima.sourceforge.io/"
  url "https://downloads.sourceforge.net/project/maxima/Maxima-source/5.50.0-source/maxima-5.50.0.tar.gz"
  sha256 "0bc4b5e11fe153ef20b24a3a816b668ece5378cc738fa24ca426b62fd6d8fc37"
  license "GPL-2.0-only"
  revision 5
  compatibility_version 1

  livecheck do
    url :stable
    regex(%r{url=.*?/maxima[._-]v?(\d+(?:\.\d+)+)\.t}i)
  end

  bottle do
    manifest_sha256 "69fcdeb63e735b55444e879b15a9be1775d197e54c66875e150944ae4bdb77ba"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "07b650427ecea00a04666dd8b4f0d99621192a7bd4eb50972d41b2602ce43095"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d24aeb0b9b57b57fb19f0466969c1f840263ddc381e318a39421343ad70c25fa"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "54999738a053d065e805c7d0b949a05c7590da5ba8bf0a017e4342920c70409d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fd37351ecc8ff97c5573e825e414241de610d4e5ed39a3490bf29da9e9718e4e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "112d28aa8195f9685cdf1d0e23c931b5213f47b3b8b848bf61fcf0af9e9b66c1"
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
