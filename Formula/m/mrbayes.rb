class Mrbayes < Formula
  desc "Bayesian inference of phylogenies and evolutionary models"
  homepage "https://nbisweden.github.io/MrBayes/"
  url "https://github.com/NBISweden/MrBayes/archive/refs/tags/v3.2.10.tar.gz"
  sha256 "09cfab9898ae6c8e0976add7745db14b13a07110080a9f56d892a49493121193"
  license "GPL-3.0-or-later"
  head "https://github.com/NBISweden/MrBayes.git", branch: "develop"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+[a-z]?)$/i)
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
  depends_on "readline"

  deny_network_access!

  def install
    # The "--disable-*" options below ensures that no -m<simd> build
    # flags are used.
    args = [
      "--with-beagle=#{formula_opt_prefix("beagle")}",
      "--disable-sse",
      "--disable-avx",
      "--disable-fma",
    ]

    # Build a program for interactive use, with Readline but without MPI.
    mkdir "nompi" do
      system "../configure", "--with-mpi=no", "--with-readline=yes", *args, *std_configure_args
      system "make"
      bin.install "src/mb" => "mb-nompi"
    end

    system "./configure", "--with-mpi=yes", *args, *std_configure_args
    system "make", "install"

    doc.install share/"examples/mrbayes" => "examples"
  end

  test do
    assert_match(/^Features:.* Beagle MPI$/, shell_output("#{bin}/mb -v"))
    assert_match(/^Features:.* Beagle readline$/, shell_output("#{bin}/mb-nompi -v"))

    cp doc/"examples/primates.nex", testpath
    cmd = "set usebeagle=yes beagledevice=cpu; mcmc ngen = 5000; sump; sumt;"
    inreplace "primates.nex", "end;", cmd + "\n\nend;"

    ["mb", "mb-nompi"].each do |program|
      beagle_output = pipe_output(bin/program, "showbeagle\nquit\n")
      assert_match "Available resources reported by beagle library:", beagle_output
      assert_match "Resource 0:", beagle_output

      mkdir program do
        cp testpath/"primates.nex", "."
        system bin/program, "primates.nex"
      end
    end
  end
end
