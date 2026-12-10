class Sprocket < Formula
  desc "Bioinformatics workflow engine built on the Workflow Description Language (WDL)"
  homepage "https://sprocket.bio"
  url "https://github.com/stjude-rust-labs/sprocket/archive/refs/tags/v0.35.0.tar.gz"
  sha256 "8cee0b120f809adb760af7b9fe7a0c371f519327af53aa936b0717c548ca5c25"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/stjude-rust-labs/sprocket.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "7cad89215e286430cae7ca5cf5fc5d74e108919c34eba65da1d0aa4afe821c6b"
    sha256 cellar: :any, arm64_golden_gate: "90da295b122ff6793d008e2d339e78a44b0e423f4f293c69f9961defa65f7082"
    sha256 cellar: :any, arm64_tahoe:       "299842e9a9905a6a763a5b5aca189ed09fbfc6b56ceed3506005278975831852"
    sha256 cellar: :any, arm64_sequoia:     "b16b8a753e4fad73c207efcc6e00f075f1b27f9af5176d8ffa3bf05533daf1a9"
    sha256 cellar: :any, arm64_linux:       "e99c05846a0a63d4f1d35f0bfecee77bf72f00e867596cc7696291aa430d9454"
    sha256 cellar: :any, x86_64_linux:      "f642f3f5c6ae0c199dd643f6f5b0308b2dc85f5d38b9b551aadf973e0c9dc4d7"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "openssl@4"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"sprocket", "completions", shells: [:bash, :zsh, :fish, :pwsh])
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/sprocket --version")

    (testpath/"hello.wdl").write <<~WDL
      version 1.2

      task say_hello {
        input {
          String greeting
          String name
        }

        command <<<
          echo "~{greeting}, ~{name}!"
        >>>

        output {
          String message = read_string(stdout())
        }

        runtime {
          container: "ubuntu:latest"
        }
      }
    WDL

    output = shell_output("#{bin}/sprocket inputs --target say_hello #{testpath}/hello.wdl")
    assert_match <<~JSON.strip, output
      {
        "say_hello.greeting": "String <REQUIRED>",
        "say_hello.name": "String <REQUIRED>"
      }
    JSON
  end
end
