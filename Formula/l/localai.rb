class Localai < Formula
  desc "OpenAI alternative"
  homepage "https://localai.io"
  url "https://github.com/mudler/LocalAI/releases/download/v5.2.0/LocalAI-v5.2.0-source.tar.gz"
  sha256 "70a69b7b03bb3176bff1e763363215905f0272a9ad762e2b0bc8280164add0f8"
  license "MIT"
  head "https://github.com/mudler/LocalAI.git", branch: "master"

  bottle do
    manifest_sha256 "5b97457177d6047e994240f32e5e08bf959026c194c40b797531a2cbc35aec04"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "84730d205868d650af8fbcf0c4a8d86865f3123de129be69cebdb2124b3f361b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fa1c4e5205a1a9941b05c5f2c6d91f4a799e735c6135c6d30bec9ec795041de2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d6e01a53c18e53a1b9f694e86245c7afde6ea4fc89d19f2f7c941d135584e35a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "78d03dbfb71b5aab1c53dcc3acf867a5a0c34d61501f50f98670e6d0ca9619da"
    sha256 cellar: :any,                 x86_64_linux:      "280d5c8741e23877935fda2b9a8b5951e8f384903441283a5e706ebf4d3d661e"
  end

  depends_on "go" => :build
  depends_on "node" => :build
  depends_on "protobuf" => :build
  depends_on "protoc-gen-go" => :build
  depends_on "protoc-gen-go-grpc" => :build

  def install
    ENV["SDKROOT"] = MacOS.sdk_path if OS.mac?

    system "make", "build", "VERSION=#{version}"
    bin.install "local-ai"
  end

  test do
    addr = "127.0.0.1:#{free_port}"

    # The add-on owner opens `/` at startup, which the Linux test sandbox denies
    with_test_process(bin/"local-ai", "run", "--address", addr, "--addons-enabled=false") do
      sleep 5

      response = shell_output("curl -s -i #{addr}/readyz")
      assert_match "HTTP/1.1 200 OK", response
    end
  end
end
