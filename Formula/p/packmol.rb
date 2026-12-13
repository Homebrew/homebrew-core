class Packmol < Formula
  desc "Packing optimization for molecular dynamics simulations"
  homepage "https://m3g.github.io/Packmol.jl/"
  url "https://github.com/m3g/Packmol.jl/archive/refs/tags/v100.4.0.tar.gz"
  sha256 "bd5c2b5703eefad30ce382de348957aa335e77938912f8aee079e073e28f18cb"
  license "MIT"
  head "https://github.com/m3g/Packmol.jl.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "e37477e26711576966410fbad35f53f1499bd5865139ead7aed8aae1c1757442"
    sha256 cellar: :any,                 arm64_golden_gate: "1686b459b9034af366475928519f3596406cfdac7bd30c22242d508a3c11268c"
    sha256 cellar: :any,                 arm64_tahoe:       "c02671b749efd890c2608698f114ec810a24ee91009ba69b53bb3ce6bb36ba9d"
    sha256 cellar: :any,                 arm64_sequoia:     "d291198ee651cf540a1cd53850f712b270ada0d3ff4f8d2d11d28c82aac5cc7d"
    sha256 cellar: :any,                 arm64_sonoma:      "3c9546629911f4bd7314ccb598d91fe8e31350e439c278913f48a5e3e9a1fe01"
    sha256 cellar: :any,                 sonoma:            "081ef94789008bd380bd0b2257ff28f01135a4b89298da5ef0f2c1c65438f434"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ab0ab010ac32a4dd77f31fb3967f05c819e808e05575979cb5f2c65fb0a4f1c7"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "7cedd3c08ab2a8215cb18f527ef1c36c0466df83f58e85ee0d6ca34a9ca76b5f"
  end

  depends_on "julia"

  resource "homebrew-testdata", :test do
    url "https://github.com/m3g/MolSimTestFiles/releases/download/packmol_tutorials-v1/packmol_tutorials.tar.gz"
    sha256 "3475bc493feada562c4365fe37e6662291df889108f9ba94487463c9276b3539"
  end

  allow_network_access! :build

  def install
    ENV["JULIA_DEPOT_PATH"] = buildpath/".julia"
    ENV["JULIA_PKG_PRECOMPILE_AUTO"] = "0"

    # Link against brewed `julia` instead of bundling a private copy of its libraries
    # PR ref: https://github.com/m3g/Packmol.jl/pull/155
    inreplace "juliac/build.jl" do |s|
      s.gsub! 'rpath="@bundle",', ""
      s.gsub! "bundle_products(bundle)", ""
    end

    system "julia", "--project=juliac", "-e", "using Pkg; Pkg.instantiate()"
    system "julia", "--project=juliac", "juliac/build.jl", "build"
    bin.install "build/packmol"
  end

  test do
    testpath.install resource("homebrew-testdata")
    (testpath/"interface.inp").write <<~EOS
      tolerance 2.0
      filetype xyz
      output interface.xyz
      structure water.xyz
        number 100
        inside box -10. 0. 0. 0. 20. 20.
      end structure
      structure chlor.xyz
        number 20
        inside box 0. 0. 0. 10. 20. 20.
      end structure
    EOS
    system bin/"packmol < interface.inp"
    assert_equal "400", (testpath/"interface.xyz").readlines.first.strip
  end
end
