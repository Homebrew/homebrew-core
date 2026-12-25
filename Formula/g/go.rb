class Go < Formula
  desc "Open source programming language to build simple/reliable/efficient software"
  homepage "https://go.dev/"
  url "https://go.dev/dl/go1.28rc1.src.tar.gz"
  mirror "https://fossies.org/linux/misc/go1.28rc1.src.tar.gz"
  sha256 "5a3034baa92b62f89165c62094a346343438bf57eb6938ef60767835da2dddc2"
  license "BSD-3-Clause"
  compatibility_version 16
  head "https://go.googlesource.com/go.git", branch: "master"

  livecheck do
    url "https://go.dev/dl/?mode=json"
    regex(/^go[._-]?v?(\d+(?:\.\d+)+)[._-]src\.t.+$/i)
    strategy :json do |json, regex|
      json.map do |release|
        next if release["stable"] != true
        next if release["files"].none? { |file| file["filename"].match?(regex) }

        release["version"][/(\d+(?:\.\d+)+)/, 1]
      end
    end
  end

  bottle do
    manifest_sha256 "2786a85e16fdbf3883755337bd849d85b0cd6e302dfb6da0e4383b3d50190480"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "26d67b1ae0bfe5cacd9abdf6c01894f10fd1940df5873b01fc2966ab5e78c86a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "26d67b1ae0bfe5cacd9abdf6c01894f10fd1940df5873b01fc2966ab5e78c86a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "26d67b1ae0bfe5cacd9abdf6c01894f10fd1940df5873b01fc2966ab5e78c86a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "90e3894e244580afe37c29caba40d7205c042b431e1af74886f85cb30b733b96"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "45a5725ed90be6e825c51d1fdf32c379bdf9a06a6c45d62bbd1ebd0ed5aff2ed"
  end

  on_macos do
    depends_on macos: :monterey
  end

  # Don't update this unless this version cannot bootstrap the new version.
  resource "gobootstrap" do
    checksums = {
      "darwin-arm64" => "8b4ad658d0e26c675a8ea1577dd19720e0abaa71d1b74745fb780e271889674d",
      "darwin-amd64" => "2fe7122cfcb50fd1e41e804402900c9ff142bd00aa9e4ffaa0de4f0340b0b5e6",
      "linux-arm64"  => "f9d17b1a3568a74cf5ff519f43de64dd6b90460fb0fc875324b3df8aba991428",
      "linux-amd64"  => "625e6b3f7170876645a980a9c5813c1bba8b3182ba2d06f002b8dcbb599b9f1f",
    }

    # Every even version bumps bootstrap to the previous even version
    # https://github.com/golang/go/issues/77341
    version "1.26.12"

    on_arm do
      on_macos do
        url "https://go.dev/dl/go#{version}.darwin-arm64.tar.gz"
        sha256 checksums["darwin-arm64"]
      end
      on_linux do
        url "https://go.dev/dl/go#{version}.linux-arm64.tar.gz"
        sha256 checksums["linux-arm64"]
      end
    end
    on_intel do
      on_macos do
        url "https://go.dev/dl/go#{version}.darwin-amd64.tar.gz"
        sha256 checksums["darwin-amd64"]
      end
      on_linux do
        url "https://go.dev/dl/go#{version}.linux-amd64.tar.gz"
        sha256 checksums["linux-amd64"]
      end
    end
  end

  deny_network_access!

  def install
    libexec.install Dir["*"]
    (buildpath/"gobootstrap").install resource("gobootstrap")
    ENV["GOROOT_BOOTSTRAP"] = buildpath/"gobootstrap"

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
