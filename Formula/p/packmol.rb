class Packmol < Formula
  desc "Packing optimization for molecular dynamics simulations"
  homepage "https://m3g.github.io/Packmol.jl/"
  url "https://github.com/m3g/Packmol.jl/archive/refs/tags/v100.4.0.tar.gz"
  sha256 "bd5c2b5703eefad30ce382de348957aa335e77938912f8aee079e073e28f18cb"
  license "MIT"
  revision 1
  head "https://github.com/m3g/Packmol.jl.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "26ea62da154efd8b188a3d1cf75beeb11342fe25621be6dcbc3607a3db7d8510"
    sha256 cellar: :any, arm64_golden_gate: "515adbf3dd96691946deaca17f930d7f97b898b84aa2690f6f4ec7d5479c655b"
    sha256 cellar: :any, arm64_tahoe:       "0e5348febd45789e8bad791a4798c678a9b1bb1898e3259c5942076875da95c8"
    sha256 cellar: :any, arm64_sequoia:     "490a2da7f9d2d18b79c7064e12991103357cc2d0501941686548ba7d7def3def"
    sha256               arm64_linux:       "5e108f3397ccfe9d444bd0c6d036988497fee346f8711deaea024e58b6d20474"
    sha256               x86_64_linux:      "16c1323e2d27a295c9b22ab654f56fcda03cfc436a154869ee51bd57bfd053aa"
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

    # Find `libjulia-internal` after `julia` revision bumps, as its default rpath is in the Cellar
    ENV.append_path "HOMEBREW_RPATH_PATHS", formula_opt_lib("julia")/"julia" if OS.linux?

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
