class Buffa < Formula
  desc "Pure-Rust Protocol Buffers implementation with editions support"
  homepage "https://github.com/anthropics/buffa"
  url "https://github.com/anthropics/buffa/archive/refs/tags/v0.10.0.tar.gz"
  sha256 "37a7afd8a2bde3356c3f35ecc7e927a07096b34188ee85cc23e0a89edc551fd8"
  license "Apache-2.0"
  head "https://github.com/anthropics/buffa.git", branch: "main"

  bottle do
    manifest_sha256 "836d6ba31c78756c8d1930933cab1735e9883352aafc1071058b878b3372fe8c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "32275369d9d152f7b4730804aafa7f49d3f7daa8ffe357f51a13b085c21bfb89"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6079f0ca088d9daf664af5f8baa510eabfa81bc1ee88c2804c6d4dc3a4fb4283"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bb3adf9343ca193f6d1758e98967a4e0244b0f940979e9da86c23590935dc13d"
    sha256 cellar: :any,                 arm64_linux:       "b9c6681d6694202c2beb8817065ea253fe10b24c134dd9be8554aeeab7b7d92e"
    sha256 cellar: :any,                 x86_64_linux:      "a270bf84c6c7b2868652c92cbfbc3c537df9f1d57feeda4cf284a0fabd424923"
  end

  depends_on "rust" => :build
  depends_on "protobuf"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "protoc-gen-buffa")
    system "cargo", "install", *std_cargo_args(path: "protoc-gen-buffa-packaging")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/protoc-gen-buffa --version")

    (testpath/"sample.proto").write <<~PROTO
      syntax = "proto3";
      package example.v1;

      message Greeting {
        string message = 1;
      }
    PROTO

    (testpath/"gen").mkpath
    system "protoc",
           "--plugin=protoc-gen-buffa=#{bin}/protoc-gen-buffa",
           "--plugin=protoc-gen-buffa-packaging=#{bin}/protoc-gen-buffa-packaging",
           "--buffa_out=gen",
           "--buffa-packaging_out=gen",
           "sample.proto"

    assert_match "pub struct Greeting", (testpath/"gen/sample.rs").read
    assert_match "pub mod example", (testpath/"gen/mod.rs").read
  end
end
