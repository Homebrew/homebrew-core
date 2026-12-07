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
    manifest_sha256 "24f016931ed0c2648d1b55f82f8d3b5c2cead3da04846323670e7bb6277a071b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "de02eaf21a1219407cc9145db2b6fc5eced62c4c919d049dae4c2d3b2a6f1739"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1c810d1d22fcb57173e3e4e81918a027f56eefc6498df17eb1854fa389170cb8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "28fb63358f0092eb2e08576e4b57ccf11552a826ae3076863077dd4f5cfe15b2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "daa8b7fb77262837d5010ae8fd775960c20626736ef8ada001a2b3c31627c105"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3e469b4b6b94c4a588e4dcb550497652c7cfd43d8615fb180ac54cc725a575f0"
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
