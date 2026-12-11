class Planetiler < Formula
  desc "Flexible tool to build planet-scale vector tilesets from OpenStreetMap data fast"
  homepage "https://github.com/onthegomap/planetiler"
  url "https://github.com/onthegomap/planetiler/archive/refs/tags/v0.11.2.tar.gz"
  sha256 "90a779783d4c55d64c25f534ff4024482ab299d336e5db5949836b026ff02fc4"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "45673e2b78d5516724c47c6f1cdcaab6c91444148fafcda714ddc6bcd5fa3b16"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7834d18c4a400ed2dee80e9477f627de67c1f94358c35b3656464a344aeb09f4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "04162cc4b9f25044436a63f72f5e253cd67f505730a880ef3795e0b11e94bcc7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8d4e0e90f93ad02ecae1ceac2afe1990da312928b604d54d6c4b4b1716779502"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3a2a260c29622a0de43c39528bbb833af4761358c1ca93c52deb3320e34177bd"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "b8883415c3960390eb5d608dd10a59c23c020411012be25d0d19363b3d0caeca"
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
