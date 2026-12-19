class Localai < Formula
  desc "OpenAI alternative"
  homepage "https://localai.io"
  url "https://github.com/mudler/LocalAI/releases/download/v5.3.0/LocalAI-v5.3.0-source.tar.gz"
  sha256 "37cd9083eb18126773ded62830f90704b37612f98498db16f7648b808f781f16"
  license "MIT"
  revision 1
  head "https://github.com/mudler/LocalAI.git", branch: "master"

  bottle do
    manifest_sha256 "9e0d5a998cb4016c6e2beac3804e392d9dfe65471dc112126467f8dcd23d556b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3ba46986e60244e17a5f9e74aabcd2d8fc044a9d9e71f627ee1133c07b945f63"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8d316f114298c9861519e377caabad31f4b901baeaf3e765a71eee49d1cefcf0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1c086f1a5041fb2ab09fe61b4c562e26167c5d988b051b29d104f8f5aa5b996a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8b2bb1896406f7c330a61016c125ae01d3ebccd5963d6f6c075f5f16649207aa"
    sha256 cellar: :any,                 x86_64_linux:      "ffd8de730fd0bf985b4656d634e30809f3cb11f2e5f8ede8f035ddcf7510ce72"
  end

  depends_on "go" => :build
  depends_on "node" => :build
  depends_on "protobuf" => :build
  depends_on "protoc-gen-go" => :build
  depends_on "protoc-gen-go-grpc" => :build

  def install
    ENV["SDKROOT"] = MacOS.sdk_path if OS.mac?

    # Upstream only treats a `v`-prefixed version as a tagged release
    system "make", "build", "VERSION=v#{version}"
    bin.install "local-ai"
  end

  test do
    assert_match "v#{version}", shell_output("#{bin}/local-ai --version")

    addr = "127.0.0.1:#{free_port}"

    # The add-on owner opens `/` at startup, which the Linux test sandbox denies
    with_test_process(bin/"local-ai", "run", "--address", addr, "--addons-enabled=false") do
      sleep 5

      response = shell_output("curl -s -i #{addr}/readyz")
      assert_match "HTTP/1.1 200 OK", response
    end
  end
end
