class Cadence < Formula
  desc "Resource-oriented smart contract programming language"
  homepage "https://cadence-lang.org/"
  url "https://github.com/onflow/cadence/archive/refs/tags/v1.10.9.tar.gz"
  sha256 "11a9cec3090c3e5cd68ef4858ece8f303f4eaafb8676c245e3ab5a4a6c83738e"
  license "Apache-2.0"
  head "https://github.com/onflow/cadence.git", branch: "master"

  # Upstream uses GitHub releases to indicate that a version is released
  # (there's also sometimes a notable gap between when a version is tagged and
  # and the release is created), so the `GithubLatest` strategy is necessary.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "66d53a7bbd67d6422c9e4d754cd312d70d13cafa4cabb340314b5cabe133799d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1dbfb99480d1aacbca7b2a2b11954a55b54319eff4e9e12e5a3f8c66ebde0b34"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1dbfb99480d1aacbca7b2a2b11954a55b54319eff4e9e12e5a3f8c66ebde0b34"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1dbfb99480d1aacbca7b2a2b11954a55b54319eff4e9e12e5a3f8c66ebde0b34"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d675c43c6adb9326403bf30cec4b64d4d40417d6498b80db9141980a06da26c6"
    sha256 cellar: :any,                 x86_64_linux:      "53de5cfa29e66b47dec5bc51d66eaae4121b19aa7465aa5d1e3fc05699a0c191"
  end

  depends_on "go" => :build

  conflicts_with "cadence-workflow", because: "both install a `cadence` executable"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/main"
  end

  test do
    # from https://cadence-lang.org/docs/tutorial/hello-world
    (testpath/"hello.cdc").write <<~EOS
      access(all) contract HelloWorld {

          // Declare a public (access(all)) field of type String.
          //
          // All fields must be initialized in the initializer.
          access(all) let greeting: String

          // The initializer is required if the contract contains any fields.
          init() {
              self.greeting = "Hello, World!"
          }

          // Public function that returns our friendly greeting!
          access(all) view fun hello(): String {
              return self.greeting
          }
      }
    EOS
    system bin/"cadence", "hello.cdc"
  end
end
