class Localai < Formula
  desc "OpenAI alternative"
  homepage "https://localai.io"
  url "https://github.com/mudler/LocalAI/releases/download/v5.1.0/LocalAI-v5.1.0-source.tar.gz"
  sha256 "fa42340a76dc1cbbfdacf2779f21c7b4858221237a7a94e9fe695ec6f9166164"
  license "MIT"
  head "https://github.com/mudler/LocalAI.git", branch: "master"

  bottle do
    manifest_sha256 "703923e69a1515dab1d4f46191e64d5930615322e52dbd900def132b137290ab"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6aaa4025d3924e30ebe39d301c706a36613a46eff4e1258b3238c5069b6aff90"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ae556cfcadda80e13abe43e0c76ad54f4e72ee01999f9e9bfd06e449f9a2728e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8553117680de661070a23b3ea0905d03541379aae63fbc13ef8210ec7a861cdf"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c07f1faf9552f352cd3bc8604cfe3ceb0479ba315627d1ff52b79192c3d878e7"
    sha256 cellar: :any,                 x86_64_linux:      "2c74765fe0bef24e5bf6c4d71e8a56be8d619c22251e54c29b2f81364f819ddc"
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
