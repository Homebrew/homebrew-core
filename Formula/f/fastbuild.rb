class Fastbuild < Formula
  desc "High performance build system for Windows, OSX and Linux"
  homepage "https://fastbuild.org/"
  url "https://github.com/fastbuild/fastbuild/archive/refs/tags/v1.21.tar.gz"
  sha256 "e1f1827d633536e92cbe88b740ca1d2614ae5a5b5f845663f823b45e2ef04fc2"
  license "Zlib"

  bottle do
    manifest_sha256 "01013a6a80ab8fe7cd8387abe26b88c13141e78bea2968bd1245985796a79476"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "acc5a7ffb83c17fdfdeb25ba246a266640d1f6ffbb0739272b9189b01fef781a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "acc5a7ffb83c17fdfdeb25ba246a266640d1f6ffbb0739272b9189b01fef781a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "36e8da6e89c9d14cb5ece45a5f8931f4079ce8bcf6c4c6c1f45cd20c71193e5e"
    sha256 cellar: :any,                 x86_64_linux:      "dfbe5fa64abcb1c47ca23e99f41a63c520fc372f96d3491b74e48cb150ee53a1"
  end

  on_linux do
    depends_on arch: :x86_64 # no bootstrap for arm64 Linux
  end

  resource "bootstrap-fastbuild" do
    livecheck do
      url "https://fastbuild.org/downloads/"
      regex(/v?(\d+(?:\.\d+)+)/i)
    end

    on_macos do
      url "https://fastbuild.org/downloads/v1.21/FASTBuild-OSX-x64%2BARM-v1.21.zip"
      sha256 "c39e9712266faaae7a7931d28c0ef5d362b0a7ea6f34e80ace5f4ce7490c5e7a"
    end
    on_linux do
      url "https://fastbuild.org/downloads/v1.21/FASTBuild-Linux-x64-v1.21.zip"
      sha256 "ed7ba2d1e1ffd00d39d5796357439a5881a80fc0b2864d19783015692c7da8d8"
    end
  end

  deny_network_access!

  def install
    resource("bootstrap-fastbuild").stage buildpath/"bootstrap"
    fbuild = buildpath/"bootstrap/fbuild"
    chmod "+x", fbuild
    # Fastbuild doesn't support compiler detection, see
    # https://github.com/fastbuild/fastbuild/issues/511
    # and https://fastbuild.org/docs/functions/compiler.html
    inreplace "External/SDK/GCC/GCC.bff", /(?<=#define )USING_GCC_9/, "USING_GCC_13" if OS.linux?

    os = OS.mac? ? "OSX" : "Linux"
    arch = Hardware::CPU.arm? ? "ARM" : "x64"
    host = "#{arch}#{os}-Release"

    cd "Code" do
      system fbuild, "All-#{host}"
    end
    %w[FBuild FBuildWorker].each do |t|
      bin.install "tmp/#{host}/Tools/FBuild/#{t}/#{t.downcase}"
    end
  end

  test do
    (testpath/"hello.c").write <<~C
      #include <stdio.h>
      int main(void) {
        printf("Hello\\n");
        return 0;
      }
    C
    (testpath/"fbuild.bff").write <<~BFF
      .CompilerInputPattern = '*.c'
      .Compiler = '#{ENV.cc}'
      .CompilerOptions = '-c "%1" -o "%2"'
      .Linker = '#{ENV.cc}'
      .LinkerOptions = '"%1" -o "%2"'
      ObjectList( 'HelloWorld-Lib' )
      {
        .CompilerInputPath  = '\\'
        .CompilerOutputPath = '\\'
      }
      Executable('HelloWorld')
      {
        .Libraries = { 'HelloWorld-Lib' }
        .LinkerOutput  = 'hello'
      }
      Alias('all') { .Targets = { 'HelloWorld' } }
    BFF
    system bin/"fbuild"
    assert_equal "Hello", shell_output("./hello").chomp
  end
end
