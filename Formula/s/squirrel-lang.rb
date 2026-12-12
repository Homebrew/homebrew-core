class SquirrelLang < Formula
  desc "High level, imperative, object-oriented programming language"
  homepage "http://www.squirrel-lang.org"
  license "MIT"
  head "https://github.com/albertodemichelis/squirrel.git", branch: "master"

  stable do
    url "https://downloads.sourceforge.net/project/squirrel/squirrel3/squirrel%203.2%20stable/squirrel_3_2_stable.tar.gz"
    sha256 "211f1452f00b24b94f60ba44b50abe327fd2735600a7bacabc5b774b327c81db"

    # Add missing file in 3.2 tarball for CMake build
    # Issue ref: https://github.com/albertodemichelis/squirrel/issues/269
    resource "squirrel-config.cmake.in" do
      url "https://raw.githubusercontent.com/albertodemichelis/squirrel/refs/tags/v3.2/squirrel-config.cmake.in"
      sha256 "5c497006fb43c60e664129f134f4967c535cc3bfa93099bc7a0cf96c534ef7c2"
    end

    # Backport CMake fix for version number. Convert git diff to work on DOS files.
    patch do
      file "Patches/squirrel-lang/af69eb70844d5830c99d24e671352b2e5e0fe255.diff"
      directory "squirrel3"
      type :backport
      resolves "https://github.com/albertodemichelis/squirrel/pull/247"
    end

    # Backport addition of squirrel.pc. Convert git diff to work on DOS files.
    patch do
      file "Patches/squirrel-lang/8bf504ffc6c2c88dec036f6475f35f84d26bf878.diff"
      directory "squirrel3"
      type :backport
      resolves "https://github.com/albertodemichelis/squirrel/pull/264"
    end

    # Backport fix for CVE-2022-30292. Convert git diff to work on DOS files.
    patch do
      file "Patches/squirrel-lang/a6413aa690e0bdfef648c68693349a7b878fe60d.diff"
      directory "squirrel3"
      type :backport
      resolves "CVE-2022-30292"
    end
  end

  livecheck do
    url :stable
    regex(%r{url=.*?/squirrel[._-]v?(\d+(?:[_-]\d+)+)[._-]stable\.t}i)
    strategy :sourceforge do |page, regex|
      page.scan(regex).map { |match| match.first.tr("_", ".") }
    end
  end

  no_autobump! because: :incompatible_version_format

  bottle do
    manifest_sha256 "4e109371dbbbe953f11c3cc343285887bde12b2fce54d251fac54f5a28f6af80"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "921cfc2924eebe136d4f775b68d28edfdf67f99a4214125e0b36dae930bf95f2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a6f3d550f92933219ee049367a983388c573214b498782f3b53b78b1d0b4aaa4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c69026132fadde7bb41e0e27e9b59a697bf8cd34890b2533decb9a5bf577f08c"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:      "fc0172703a066072344effffa54a83bfa9cb9ed019e1dce5f95d555479d32d66"
    sha256 cellar: :any_skip_relocation, arm64_ventura:     "c7e75c2f1186ed55390936d42640165a9d14e7545850d8a0e36429b385f75611"
    sha256 cellar: :any_skip_relocation, sonoma:            "a6cbfceef8cc3dd290df3502851c6825d556e1de243577a77e1d5ec791d53e2c"
    sha256 cellar: :any_skip_relocation, ventura:           "84b89afca8ac2aebb170f9465f60338bde3bea89f6fa5ef94b0d59c3e16147ca"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7a93f8baacd46111ca23a759b1982217b9f17b9191f638c6cd8773d377f1d6b1"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "d9107cb3585f85f4bed3a63a5f0ab579c559b805b316e955c4e1ee6e8fa23685"
  end

  depends_on "cmake" => :build

  conflicts_with "sequoia-sq", "sq", because: "both install `sq` binaries"

  deny_network_access!

  def install
    # The tarball files are in a subdirectory, unlike the upstream repository.
    # Moving tarball files out of the subdirectory allows us to use the same
    # build steps for stable and HEAD builds.
    squirrel_subdir = "squirrel#{version.major}"
    if Dir.exist?(squirrel_subdir)
      mv Dir["squirrel#{version.major}/*"], "."
      rmdir squirrel_subdir
      resource("squirrel-config.cmake.in").stage(buildpath)
    end

    system "cmake", "-S", ".", "-B", "build",
                    "-DCMAKE_INSTALL_RPATH=#{rpath}",
                    "-DDISABLE_STATIC=ON",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    doc.install %w[etc samples]
  end

  test do
    (testpath/"hello.nut").write <<~NUT
      print("hello");
    NUT
    assert_equal "hello", shell_output("#{bin}/sq #{testpath}/hello.nut").chomp
  end
end
