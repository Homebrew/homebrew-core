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
    manifest_sha256 "adeb0cccb631e4115a832c224022d33382da0ab3adc583471ee9923145afaa70"
    sha256 cellar: :any, arm64_golden_gate: "ab0e960bce4b062c823f45f23c3a5f4d0c58be2207b1f8c850a73d2f8aabf040"
    sha256 cellar: :any, arm64_tahoe:       "789be6aa005a4ccdcb420b2922b9d80e8928ab41fa73be80d5714185bd69cfb7"
    sha256 cellar: :any, arm64_sequoia:     "81038ce933afbd0b6d69b380e25e3fa7d2df5738adccf2cfbe20ccffb7962ec8"
    sha256 cellar: :any, arm64_linux:       "ec9df2afa65828d205bbd98ce307b080ef7d11cb42a86e1837ebdce199753684"
    sha256 cellar: :any, x86_64_linux:      "bdc259279cd67b53dc0827818f36bd0f209acd938fd99d4dfd1bee5933082931"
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
