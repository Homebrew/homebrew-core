class Morphe < Formula
  desc "Desktop app and CLI for patching Android apps with Morphe"
  homepage "https://github.com/MorpheApp/morphe-desktop"
  url "https://github.com/MorpheApp/morphe-desktop/archive/refs/tags/v2.6.2.tar.gz"
  sha256 "c2c8a66720a494951e56f9a54c28c4f734f5a7a8ffb1ed5578d8d3e9b91381b6"
  license "GPL-3.0-only"

  bottle do
    manifest_sha256 "9af7337c3978d3f302793c15b2f98f67b5a360718c997618f541b30608c47d99"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f6394b552833fa043ced97ae868f8cc252db0278a42df72a49270ed51bb7656c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f6394b552833fa043ced97ae868f8cc252db0278a42df72a49270ed51bb7656c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f6394b552833fa043ced97ae868f8cc252db0278a42df72a49270ed51bb7656c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3bd997512a832e3768ac731568d14bc6e611e6aa77fd458d1c2f29e36dc74f8c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3bd997512a832e3768ac731568d14bc6e611e6aa77fd458d1c2f29e36dc74f8c"
  end

  depends_on "gradle" => :build
  depends_on "openjdk"

  resource "morphe-patcher" do
    url "https://github.com/MorpheApp/morphe-patcher/archive/refs/tags/v2.8.1.tar.gz"
    sha256 "47b68b0bd66f1ca9298d54b2dff1387d09ddc9bc19d152edbfb21ad69ccf7f31"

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
