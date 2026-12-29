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
    manifest_sha256 "39efd291e6dc1289745494681b989d5c698c6d28b8776facbac613cf8d82c5b8"
    sha256 cellar: :any, arm64_golden_gate: "31254e3c5b3058476852fce9baed19ba4088368f20a9f864c7510fcbf195b3cb"
    sha256 cellar: :any, arm64_tahoe:       "12b8120903c37435076b696abfdd7e8f3ddd28aac1c402d942ea88cec93736b0"
    sha256 cellar: :any, arm64_sequoia:     "dbe0ebd73ae83913390a6c8c4fc7df245d909dab5826ecca4e1b0f6043177f47"
    sha256               arm64_linux:       "f485338262ac4c19d95186cc0bd273d36c78ec9a6c25803a723b7ed29dc3dddc"
    sha256               x86_64_linux:      "5e7cb93b4bb434981cdaaa3858048fbe7a63c6696211e6140c140beef82b6362"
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
