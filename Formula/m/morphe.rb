class Morphe < Formula
  desc "Desktop app and CLI for patching Android apps with Morphe"
  homepage "https://github.com/MorpheApp/morphe-desktop"
  url "https://github.com/MorpheApp/morphe-desktop/archive/refs/tags/v2.7.0.tar.gz"
  sha256 "8a0024635d8e6ecb2ac7b6244065f3a0592f5e13d229beaadaf8be50ed59fae3"
  license "GPL-3.0-only"

  bottle do
    manifest_sha256 "2f02c32b571255c2daf1c701a19245a1321175e574100703c453a24a185517fb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cb02302d4eb5461e55e049a9ac082f59a4fcdd50d8331ef5633c728412fd8282"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cb02302d4eb5461e55e049a9ac082f59a4fcdd50d8331ef5633c728412fd8282"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cb02302d4eb5461e55e049a9ac082f59a4fcdd50d8331ef5633c728412fd8282"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "10c64b6f4c55608b8948f6891912865ec7cd6142d83285d397b87a259a066d75"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "10c64b6f4c55608b8948f6891912865ec7cd6142d83285d397b87a259a066d75"
  end

  depends_on "gradle" => :build
  depends_on "openjdk"

  resource "morphe-patcher" do
    url "https://github.com/MorpheApp/morphe-patcher/archive/refs/tags/v2.9.0.tar.gz"
    sha256 "89a687fb884564c4598a18f58c7d681106490fc33e7e6b6e988385667926ed6f"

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
