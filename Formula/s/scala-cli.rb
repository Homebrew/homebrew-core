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
    manifest_sha256 "ae7f28bc6f9e93fb5dd46e2c062fffa71ec753bf9cd016af3d92390a2f765b53"
    sha256               arm64_golden_gate: "534cd1a84794175050364a180c1db22ec06697bbe437e7b98540631cac6fdd33"
    sha256               arm64_tahoe:       "4589ace887e2c19d4c8139e70c63fe65f3a31001e05b3125af1d703378453794"
    sha256               arm64_sequoia:     "595b512d65d3532d8872c5c1380674408959928eacce79d44bae692aae887efb"
    sha256 cellar: :any, arm64_linux:       "cd881a1f90c41fffcf5c252fa6c8b58af55bebd0932dfd8876d768df912130c8"
    sha256 cellar: :any, x86_64_linux:      "654b474c77e4c7ccac694ae5d0777f3303690cd843f5e225cbc7332e649e334b"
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
