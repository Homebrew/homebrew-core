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
  depends_on "openjdk"

  resource "jar" do
    url "https://github.com/onthegomap/planetiler/releases/download/v0.11.1/planetiler.jar"
    sha256 "ab583af53394d7e0218b8af209e9beb94138e64089f4cac5d087aac8b56e2d81"
  end

  allow_network_access! :test

  def install
    resource("jar").stage { buildpath.install "planetiler.jar" }
    system "make", "-C", "launcher", "unbundled", "JAR=#{buildpath}/planetiler.jar"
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
