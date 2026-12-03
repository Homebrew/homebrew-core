class Morphe < Formula
  desc "Desktop app and CLI for patching Android apps with Morphe"
  homepage "https://github.com/MorpheApp/morphe-desktop"
  url "https://github.com/MorpheApp/morphe-desktop/archive/refs/tags/v2.6.3.tar.gz"
  sha256 "1035c6daa76e0444e9072d7ac2c7525e7fbf91e1a69c4f14d00535d5bb4b7955"
  license "GPL-3.0-only"

  bottle do
    manifest_sha256 "8c34096e70144afa88a4e336aa164f055873f81fa5386a0bf4c7bd008a5f6de0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a58b2fdd182b4abf6b34f2843d7d07fb2ca677bf8fd038972a3dda83ff4e9913"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a58b2fdd182b4abf6b34f2843d7d07fb2ca677bf8fd038972a3dda83ff4e9913"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a58b2fdd182b4abf6b34f2843d7d07fb2ca677bf8fd038972a3dda83ff4e9913"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6fa6548b74788c18ae70176851d63b8d2d641cf59859d8accc909a1b594e7084"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "6fa6548b74788c18ae70176851d63b8d2d641cf59859d8accc909a1b594e7084"
  end

  depends_on "gradle" => :build
  depends_on "openjdk"

  resource "morphe-patcher" do
    url "https://github.com/MorpheApp/morphe-patcher/archive/refs/tags/v2.8.2.tar.gz"
    sha256 "6609aa158555f5d4b41de79138109ed6aaf7fe7de55f6fceb0e76527232c818e"

    livecheck do
      url "https://raw.githubusercontent.com/MorpheApp/morphe-desktop/refs/tags/v#{LATEST_VERSION}/gradle/libs.versions.toml"
      regex(/^morphe-patcher\s*=\s*"([^"]+)"/)
    end
  end

  allow_network_access! :build

  def install
    ENV["JAVA_HOME"] = Language::Java.java_home

    # Build the patcher from source because its published package requires GitHub authentication.
    resource("morphe-patcher").stage buildpath/"morphe-patcher"
    inreplace "settings.gradle.kts", 'file("../$libraryPath")', 'file("$libraryPath")'

    # Keep public dependencies on public repositories; Morphe components are built locally above.
    inreplace "build.gradle.kts", "credentials {", 'content { includeGroup("app.morphe") }; credentials {'

    # Use Homebrew's JDK instead of downloading a separate toolchain.
    inreplace "build.gradle.kts", "jvmToolchain(21)", ""

    system "gradle", "--no-daemon", "-Pkotlin.jvm.target.validation.mode=ignore", "shadowJar"

    libexec.install "build/libs/morphe-desktop-#{version}-all.jar" => "morphe.jar"
    (bin/"morphe").write <<~SH
      #!/bin/bash
      export JAVA_HOME="${JAVA_HOME:-#{formula_opt_prefix("openjdk")}}"
      export MORPHE_DATA_DIR="${MORPHE_DATA_DIR:-#{var}/morphe}"
      exec "${JAVA_HOME}/bin/java" -jar "#{libexec}/morphe.jar" "$@"
    SH
  end

  test do
    data_dir = testpath/"morphe-data"
    (data_dir/"patches").mkpath
    (data_dir/"patches/stale.mpp").write "cached patch"
    output = shell_output("MORPHE_DATA_DIR=#{data_dir} #{bin}/morphe utility clear-cache 2>&1")
    assert_match "Cache cleared", output
    refute_path_exists data_dir/"patches/stale.mpp"
  end
end
