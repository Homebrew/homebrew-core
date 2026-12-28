class ScalaCli < Formula
  desc "Scala language runner and build tool"
  homepage "https://scala-cli.virtuslab.org/"
  url "https://github.com/VirtusLab/scala-cli.git",
      tag:      "v1.20.0",
      revision: "192090b3c3924f19c550778d769bf25b7c484203"
  license "Apache-2.0"
  compatibility_version 1

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    rebuild 1
    manifest_sha256 "3d95ca368d93e3616ca97e05e586bb3679abe0a88e6e7204f49468a018cce19d"
    sha256               arm64_golden_gate: "5967d18a7e2394e67666e9e30bef9234df060865c3a6a90cc2b237093edd1449"
    sha256               arm64_tahoe:       "70a4426c5fbf651a3007a1a676600ed32ad8cb9d3ef1f90cb48a242674ca0065"
    sha256               arm64_sequoia:     "5b89a17f3b2e78970bae4d07556d34354b79db50978aed6410bff5ccc2a1ec65"
    sha256 cellar: :any, arm64_linux:       "d39f96644ed35a6c0c884cb4bc662f7957020b7e4562b608d586ff7f4b52d94c"
    sha256 cellar: :any, x86_64_linux:      "e18db841d6b4b8bd37adc7df8050f79c1d568e471022b46e6f2953c951ea9dda"
  end

  depends_on "graalvm" => :build
  depends_on "mill" => :build
  depends_on "openjdk" => :test

  on_linux do
    depends_on "zlib-ng-compat"
  end

  allow_network_access! :test

  def fetch
    ENV["GRAALVM_HOME"] = if OS.mac?
      formula_opt_libexec("graalvm")/"graalvm.jdk/Contents/Home"
    else
      formula_opt_libexec("graalvm")
    end

    # Avoid running ./mill script which downloads Zulu JDK
    system "mill", "--no-daemon", "cli[].base-image.writeDefaultNativeImageScript",
           "--scriptDest", "generate-native-image.sh"
  end

  def install
    # GraalVM resets the environment so need to explicitly set following for superenv
    required_keys = %w[
      HOMEBREW_RUBY_PATH
      HOMEBREW_CC
      HOMEBREW_CELLAR
      HOMEBREW_OPT
      HOMEBREW_LIBRARY_PATHS
      HOMEBREW_RPATH_PATHS
    ]
    native_image_env = required_keys.map { |key| "-E#{key}" }
    ENV.append "NATIVE_IMAGE_OPTIONS", native_image_env.join(" ")
    # The builder needs ~4GB of heap but defaults to ~3GB on macOS CI, where it runs out of memory
    ENV.append "NATIVE_IMAGE_OPTIONS", "-J-Xmx5g"

    system "bash", "./generate-native-image.sh"

    bin.install Dir["out/cli/*/base-image/nativeImage.dest/scala-cli"].first
  end

  test do
    ENV["SCALA_CLI_HOME"] = testpath
    ENV["COURSIER_CACHE"] = ENV["COURSIER_ARCHIVE_CACHE"] = testpath/".coursier_cache"
    ENV["COURSIER_JVM_CACHE"] = testpath/".coursier_jvm_cache"
    ENV["JAVA_HOME"] = dep("openjdk").opt_prefix

    (testpath/"Hello.scala").write <<~SCALA
      @main def hello() = println("Hello from Scala CLI")
    SCALA
    assert_match "Hello from Scala CLI", shell_output("#{bin}/scala-cli run --server=false Hello.scala")
    assert_match version.to_s, shell_output("#{bin}/scala-cli version")
  end
end
