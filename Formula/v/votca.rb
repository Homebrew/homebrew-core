class Votca < Formula
  desc "Versatile Object-oriented Toolkit for Coarse-graining Applications"
  homepage "https://www.votca.org/"
  url "https://github.com/votca/votca/archive/refs/tags/v2026.tar.gz"
  sha256 "bf5827e93aecdfd040131ef8427f49efac4ea87d30882c2eb83fea16a054fbc8"
  license "Apache-2.0"
  revision 2

  bottle do
    manifest_sha256 "ccf2b9d5e30ca29ab37b24510dab4fcc4cb5974430b239b0ec910e9be3a2c556"
    sha256 cellar: :any, arm64_golden_gate: "a2e2c7fe3430e25ec5529d3d2a290cbcc4af35af1de22be0d531a5ca9c817553"
    sha256 cellar: :any, arm64_tahoe:       "c4a641fd19c1663012e194ce3d1aa147bd2e5a8f3ba4a4c7ead4dd9a35def422"
    sha256 cellar: :any, arm64_sequoia:     "6b209b74c5c8716893dcd2f7b6c2f1f4a912ec2d8015bcd325bdc4fb5d299a07"
    sha256 cellar: :any, arm64_linux:       "cdf732a8be900818fcc5d46c2f388d3262444e885a8aad5fe4d7488f1b602bfe"
    sha256 cellar: :any, x86_64_linux:      "ede6550c43bc19c0697c60fdfc52d584ff4fed50ceca597754c268e7309b8163"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "boost"
  depends_on "eigen" => :no_linkage
  depends_on "fftw"
  depends_on "gromacs"
  depends_on "hdf5"
  depends_on "libecpint"
  depends_on "libint"
  depends_on "libxc"

  uses_from_macos "python" => :build
  uses_from_macos "expat"

  on_macos do
    depends_on "libomp"
  end

  deny_network_access!

  def install
    args = [
      "-DINSTALL_RC_FILES=OFF",
      "-DINSTALL_CSGAPPS=ON",
      "-DBUILD_XTP=ON",
      "-DENABLE_RPATH_INJECT=ON",
      "-DPYrdkit_FOUND=OFF",
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"topol.xml").write <<~XML
      <topology>
        <molecules>
          <molecule name="MOL" nmols="1" nbeads="1">
            <bead name="B" type="B" mass="1.0" q="0.0" resid="1"/>
          </molecule>
        </molecules>
      </topology>
    XML

    output = shell_output("#{bin}/csg_dump --top topol.xml")
    assert_match "I have 1 beads in 1 molecules", output
  end
end
