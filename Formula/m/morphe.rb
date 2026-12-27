class Morphe < Formula
  desc "Desktop app and CLI for patching Android apps with Morphe"
  homepage "https://github.com/MorpheApp/morphe-desktop"
  url "https://github.com/MorpheApp/morphe-desktop/archive/refs/tags/v2.9.0.tar.gz"
  sha256 "74fa5826d46608323bb2c7065ae3c6c9f7605e0b9856fb8e024741a7c92a678a"
  license "GPL-3.0-only"

  bottle do
    manifest_sha256 "be59347e36f1608830ad64f26a13ef7063e71d5ab27bebc161008738e7305238"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d377adccd79c63f5558d0209ea90aaecfbe9d3d1bdd49f939168e5cc4d7609ee"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d377adccd79c63f5558d0209ea90aaecfbe9d3d1bdd49f939168e5cc4d7609ee"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d377adccd79c63f5558d0209ea90aaecfbe9d3d1bdd49f939168e5cc4d7609ee"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b37c91357ce4c9ded7fe38d4bd7608360a54544a2e7d177cedf12d359cb495a4"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "b37c91357ce4c9ded7fe38d4bd7608360a54544a2e7d177cedf12d359cb495a4"
  end

  depends_on "gradle" => :build
  depends_on "openjdk"

  resource "morphe-patcher" do
    url "https://github.com/MorpheApp/morphe-patcher/archive/refs/tags/v2.9.2.tar.gz"
    sha256 "45a645202251197a07287a588305023a02093766895caa1b2c1ff5d71a816f35"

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
