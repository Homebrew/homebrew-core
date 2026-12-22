class Mrbayes < Formula
  desc "Bayesian inference of phylogenies and evolutionary models"
  homepage "https://nbisweden.github.io/MrBayes/"
  url "https://github.com/NBISweden/MrBayes/archive/refs/tags/v3.2.9.tar.gz"
  sha256 "03d86cbf6ef52336d3dc6d7cd73cde415bb368bba6994f0586b47083426ac17c"
  license "GPL-3.0-or-later"
  head "https://github.com/NBISweden/MrBayes.git", branch: "develop"

  livecheck do
    url "https://nbisweden.github.io/MrBayes/download.html"
    regex(%r{href=\s*.*?/NBISweden/MrBayes/archive/v?(\d+(?:\.\d+)+[a-z]?)\.t}i)
  end

  bottle do
    manifest_sha256 "59bb150c699ec2d4d1cbfa210266a14d52f98cdeb34c42dcc22f2cd96b65375a"
    sha256 cellar: :any, arm64_golden_gate: "d20c10fee249fb2bd102820244c507b1bf2163d86d397e68afc84e2f749b2712"
    sha256 cellar: :any, arm64_tahoe:       "57f6ebe1f009e290776b0ad3e04a9afb9511b5ec24d2746cdcba2c408c71dddb"
    sha256 cellar: :any, arm64_sequoia:     "401445a3d210c80679e654c8e9793dcdc713a43cefac498f7ca49599e9328ac2"
    sha256 cellar: :any, arm64_linux:       "5b40e78e1d314d3ca92bd149af5153e14f96da2d453ac8ef336825b2f6bf9e20"
    sha256 cellar: :any, x86_64_linux:      "6b828fe2205d3d305dbe92a581851784607b258144a3d27f8f6d4308a0d31d81"
  end

  depends_on "pkgconf" => :build
  depends_on "beagle"
  depends_on "open-mpi"

  deny_network_access!

  def install
    args = [
      "--with-mpi=yes",
      "--with-beagle=#{formula_opt_prefix("beagle")}",
    ]
    if Hardware::CPU.intel?
      args << "--disable-avx"
      # There is no argument to override AX_EXT SIMD auto-detection, which is done in
      # configure and adds -m<simd> to build flags and also defines HAVE_<simd> macros
      args << "ax_cv_have_sse41_cpu_ext=no"
      args << "ax_cv_have_sse42_cpu_ext=no"
      args << "ax_cv_have_sse4a_cpu_ext=no"
      args << "ax_cv_have_sha_cpu_ext=no"
      args << "ax_cv_have_aes_cpu_ext=no"
      args << "ax_cv_have_avx_os_support_ext=no"
      args << "ax_cv_have_avx512_os_support_ext=no"
    end
    system "./configure", *args, *std_configure_args
    system "make", "install"

    doc.install share/"examples/mrbayes" => "examples"
  end

  test do
    beagle_output = pipe_output(bin/"mb", "showbeagle\nquit\n")
    assert_match "Available resources reported by beagle library:", beagle_output
    assert_match "Resource 0:", beagle_output

    cp doc/"examples/primates.nex", testpath
    cmd = "mcmc ngen = 5000; sump; sumt;"
    cmd = "set usebeagle=yes beagledevice=cpu;" + cmd
    inreplace "primates.nex", "end;", cmd + "\n\nend;"
    system bin/"mb", "primates.nex"
  end
end
