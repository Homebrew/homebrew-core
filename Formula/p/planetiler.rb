class Planetiler < Formula
  desc "Flexible tool to build planet-scale vector tilesets from OpenStreetMap data fast"
  homepage "https://github.com/onthegomap/planetiler"
  url "https://github.com/onthegomap/planetiler/archive/refs/tags/v0.11.1.tar.gz"
  sha256 "8c8dbdbc4d5a2d75260d01c060ae2fb8f89516fb671868dd65eaab6d06eea6e5"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "079617ec10c6dfd54e289169fcf950f946092c81d951037136530ad391a15b91"
    sha256 cellar: :any_skip_relocation, all: "84bb2aad61b33f83dd0b8d7627946af8391ee578c6bd28b702d8f79c02de4fa3"
  end

  depends_on "go" => :build
  depends_on "maven" => :build
  depends_on "openjdk"

  # Git submodules pinned to what this planetiler release points to
  resource "planetiler-openmaptiles" do
    url "https://github.com/openmaptiles/planetiler-openmaptiles/archive/af9ee965723a85bdbc61e3712d55d4250f5de68a.tar.gz"
    version "af9ee965723a85bdbc61e3712d55d4250f5de68a"
    sha256 "971fe59feea209d3df87ed91d372d348e08b44627060430aab18ddea05903211"

    livecheck do
      url "https://api.github.com/repos/onthegomap/planetiler/contents/planetiler-openmaptiles?ref=v#{LATEST_VERSION}"
      strategy :json do |json|
        json["sha"]
      end
    end
  end

  resource "planetiler-shortbread" do
    url "https://github.com/versatiles-org/planetiler-shortbread/archive/dcde08b0789449143bc4441940330b616ac1038c.tar.gz"
    version "dcde08b0789449143bc4441940330b616ac1038c"
    sha256 "61f13d6effcde938f8ce5b107644d601c9ce284a665add9a7a4771e75ea52a68"

    livecheck do
      url "https://api.github.com/repos/onthegomap/planetiler/contents/planetiler-shortbread?ref=v#{LATEST_VERSION}"
      strategy :json do |json|
        json["sha"]
      end
    end
  end

  allow_network_access! [:build, :test]

  def install
    resources.each { |r| r.stage buildpath/r.name }

    ENV["JAVA_HOME"] = Language::Java.java_home
    # The build normally gets git revision for "planetiler version" but just set to "Homebrew" instead from this build
    system "mvn", "--batch-mode", "--no-transfer-progress", "package", "-DskipTests", "-Drevision=#{version}",
           "-Dmaven.buildNumber.revisionOnScmFailure=Homebrew", "--projects", "planetiler-dist", "--also-make"
    system "make", "-C", "launcher", "unbundled", "JAR=#{buildpath}/planetiler-dist/target/planetiler-dist-#{version}-with-deps.jar"
    libexec.install Dir["launcher/build/unbundled/*"]
    (bin/"planetiler").write_env_script libexec/"planetiler",
                                        Language::Java.java_home_env.merge(
                                          PLANETILER_CACHE_DIR: var/"planetiler",
                                        )
  end

  # Builds AOT cache using bundled resources in libexec/training, offline, so later runs start faster.
  post_install_steps do
    run "planetiler", args: ["setup"], base: :bin
  end

  test do
    system bin/"planetiler", "--area=monaco", "--only-layers=poi", "--download", "--output=#{testpath}/monaco.pmtiles"
    assert_path_exists testpath/"monaco.pmtiles"
  end
end
