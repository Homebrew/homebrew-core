class GoAT126 < Formula
  desc "Open source programming language to build simple/reliable/efficient software"
  homepage "https://go.dev/"
  url "https://go.dev/dl/go1.26.12.src.tar.gz"
  mirror "https://fossies.org/linux/misc/go1.26.12.src.tar.gz"
  sha256 "7ba849c2d7d0c485c79be44670a3693106e6c16adb373d8d50f92f5bd1003c01"
  license "BSD-3-Clause"
  compatibility_version 1

  livecheck do
    url "https://go.dev/dl/?mode=json"
    regex(/^go[._-]?v?(1\.26(?:\.\d+)*)[._-]src\.t.+$/i)
    strategy :json do |json, regex|
      json.map do |release|
        next if release["stable"] != true
        next if release["files"].none? { |file| file["filename"].match?(regex) }

        release["version"][/(\d+(?:\.\d+)+)/, 1]
      end
    end
  end

  bottle do
    manifest_sha256 "20fa7c49ed5a53615931a6f38c3b96c8b5da5045c580762b34b38ceba9b69988"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9b9f7e06d6331baeb2e15fe44a70b5777dc8fdbb8a2a712f7ca030ea1506dea6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9b9f7e06d6331baeb2e15fe44a70b5777dc8fdbb8a2a712f7ca030ea1506dea6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9b9f7e06d6331baeb2e15fe44a70b5777dc8fdbb8a2a712f7ca030ea1506dea6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "56add54352c92d6e8d2754e668907e7984e77232b1dfe16bb85f6c30a76e7173"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "604a5dea4d432abeee535be84fcc0ea7bf32e256609b20d1bccbd2f9a54dc886"
  end

  keg_only :versioned_formula

  depends_on "go" => :build

  deny_network_access!

  def install
    libexec.install Dir["*"]

    cd libexec/"src" do
      # Set portable defaults for CC/CXX to be used by cgo
      with_env(CC: "cc", CXX: "c++") { system "./make.bash" }
    end

    bin.install_symlink Dir[libexec/"bin/go*"]

    # Remove useless files.
    # Breaks patchelf because folder contains weird debug/test files
    rm_r(libexec/"src/debug/elf/testdata")
    # Binaries built for an incompatible architecture
    rm_r(libexec/"src/runtime/pprof/testdata")
    # Remove testdata with binaries for non-native architectures.
    rm_r(libexec/"src/debug/dwarf/testdata")
  end

  test do
    (testpath/"hello.go").write <<~GO
      package main

      import "fmt"

      func main() {
          fmt.Println("Hello World")
      }
    GO

    # Run go fmt check for no errors then run the program.
    # This is a a bare minimum of go working as it uses fmt, build, and run.
    system bin/"go", "fmt", "hello.go"
    assert_equal "Hello World\n", shell_output("#{bin}/go run hello.go")

    with_env(GOOS: "freebsd", GOARCH: "amd64") do
      system bin/"go", "build", "hello.go"
    end

    (testpath/"hello_cgo.go").write <<~GO
      package main

      /*
      #include <stdlib.h>
      #include <stdio.h>
      void hello() { printf("%s\\n", "Hello from cgo!"); fflush(stdout); }
      */
      import "C"

      func main() {
          C.hello()
      }
    GO

    # Try running a sample using cgo without CC or CXX set to ensure that the
    # toolchain's default choice of compilers work
    with_env(CC: nil, CXX: nil, CGO_ENABLED: "1") do
      assert_equal "Hello from cgo!\n", shell_output("#{bin}/go run hello_cgo.go")
    end
  end
end
