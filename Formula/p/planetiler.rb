class Planetiler < Formula
  desc "Flexible tool to build planet-scale vector tilesets from OpenStreetMap data fast"
  homepage "https://github.com/onthegomap/planetiler"
  url "https://github.com/onthegomap/planetiler/archive/refs/tags/v0.12.0.tar.gz"
  sha256 "5879d21783aca23c1a057bfc721f833359371cb36028afe85c4dacc75fd66407"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "ffc02c979cfb2a22b347516d0d1e587e243729bafba4d41833403cf57c54b098"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8f5d0c4d633c42c6789f1deee3af074e6dea0373caae0b393c9ff40074c1b2b4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e4756cbf219f1b867883492953845d7ac9e65cb8c1db641ed6a0fa924d34add0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3f93b706b300b6b32a432cb56cb52a1aaaff50a683198bbc5313bcbafb97fb53"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "65d546c7857cbaa5a32c1669363bdc41002f701dd2643ab74f1a187baf62ce37"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "d5696a5978dd8747e63a017de6e3ddcdce68a44c51bb31bab6412f1ad9c11449"
  end

  depends_on "go" => :build
  depends_on "maven" => :build
  depends_on "openjdk"

  # Git submodules pinned to what this planetiler release points to
  resource "planetiler-openmaptiles" do
    url "https://github.com/openmaptiles/planetiler-openmaptiles/archive/b78e40edd2fbd6ec7e50c451baa86993f9fea273.tar.gz"
    version "b78e40edd2fbd6ec7e50c451baa86993f9fea273"
    sha256 "295e4678adec0182163a0882ddb20a329fbd09a1f6ee39ebb7562de6f6d4f63b"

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
