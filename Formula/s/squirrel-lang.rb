class SquirrelLang < Formula
  desc "High level, imperative, object-oriented programming language"
  homepage "http://www.squirrel-lang.org"
  license "MIT"
  revision 1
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
    rebuild 1
    manifest_sha256 "70eb509a64f84754f2ed6b706c4749e1e4959c8d1ce0b690d5283f4de4f0fff2"
    sha256 cellar: :any, arm64_golden_gate: "47e1144af68e30977da0afa164d581f91c06ab3964c033edef50fd2404fa1ab9"
    sha256 cellar: :any, arm64_tahoe:       "83f1ec9650afdb32f4292b2f0c44df8f7b2fe59e9821b1641b8ccf984a5100b7"
    sha256 cellar: :any, arm64_sequoia:     "842a7798de115e58111a092df87a84c1a9cbb1d1e88a3626703c7be02b86a4e2"
    sha256 cellar: :any, arm64_linux:       "d64e6d1b78a61f2e3ef47d3f10198ecb87c9645d7a2062f3637b849edda807ca"
    sha256 cellar: :any, x86_64_linux:      "58e0181c39867384eb71f6fcdf4ae12886c5ed36c12995c1829d10cbce77b5eb"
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
