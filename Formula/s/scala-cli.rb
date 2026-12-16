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

  depends_on "openjdk@17" => [:build, :test]

  on_linux do
    depends_on "zlib-ng-compat"
  end

  def install
    ENV["JAVA_HOME"] = dep("openjdk").opt_prefix
    ENV["COURSIER_CACHE"] = "#{HOMEBREW_CACHE}/coursier/v1"
    ENV["COURSIER_ARCHIVE_CACHE"] = "#{HOMEBREW_CACHE}/coursier/arc"
    ENV["COURSIER_JVM_CACHE"] = "#{HOMEBREW_CACHE}/coursier/jvm"

    system "./mill", "-i", "cli[].base-image.writeDefaultNativeImageScript",
           "--scriptDest", "generate-native-image.sh"

    # Without removing shims, native-image fails with:
    #   Error: Unable to detect supported DARWIN native software development toolchain.
    #   Querying with command '.../shims/mac/super/cc -v' prints:
    #   cc: The build tool has reset ENV; --env=std required.
    # The native-image binary does not propagate HOMEBREW_RUBY_PATH to child
    # processes, so the superenv cc shim aborts. Remove shims so it uses the real C compiler.
    ENV.remove "PATH", Superenv.shims_path
    # The builder needs ~4GB of heap but defaults to ~3GB on macOS CI, where it runs out of memory
    extra = ["-J-Xmx5g"]
    if OS.linux?
      # native-image doesn't propagate env vars to the gcc subprocess it spawns,
      # so LIBRARY_PATH won't reach the linker. Inject the path directly via
      # -H:CLibraryPath so native-image passes -L to the linker command.
      zlib_lib = formula_opt_lib("zlib-ng-compat")
      extra << "-H:CLibraryPath=#{zlib_lib}"
      extra << "-H:NativeLinkerOption=-Wl,-rpath,#{zlib_lib}"
    end
    extra_flags = extra.map { |f| "'#{f}'" }.join(" ")
    inreplace "generate-native-image.sh", "'--no-fallback'",
              "'--no-fallback' #{extra_flags}"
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
