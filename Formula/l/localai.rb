class Localai < Formula
  desc "OpenAI alternative"
  homepage "https://localai.io"
  url "https://github.com/mudler/LocalAI/releases/download/v5.3.0/LocalAI-v5.3.0-source.tar.gz"
  sha256 "37cd9083eb18126773ded62830f90704b37612f98498db16f7648b808f781f16"
  license "MIT"
  revision 1
  head "https://github.com/mudler/LocalAI.git", branch: "master"

  bottle do
    manifest_sha256 "0bd639795db4175c396b270a429ea873c21bd6bbb848219491f6e54cd4e79dcc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "023dc5241b1af061064b8a540d36a4118c5a0396077a772c87eef8c92793e038"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "704ee1e9b983c9a98c0428ffc64b80267aea2c83eb2e77e971c48e21e57fc670"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c104b99c977a5fdc0bc2a5bafe5c820a66e430a672af1243930ed312c526e787"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "18ae249703675f425c2cd45f338f605db10621e9dd08f643a8d7fc56bfe1a325"
    sha256 cellar: :any,                 x86_64_linux:      "20058db67863abeadb64a9d309f91d3b1e18c4db03b7cb5f10334c199be24f0a"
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
