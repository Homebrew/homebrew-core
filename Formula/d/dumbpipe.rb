class Dumbpipe < Formula
  desc "Unix pipes between devices"
  homepage "https://dumbpipe.dev"
  url "https://github.com/n0-computer/dumbpipe/archive/refs/tags/v0.40.4.tar.gz"
  sha256 "f7fc3d4d83e96d52c53c1549c1f67a11a3dfa61cdc44d68a67dd6df116a0420f"
  license any_of: ["MIT", "Apache-2.0"]

  bottle do
    manifest_sha256 "e2e0f5c3a06567e6b944eb2f84191fa63f95f295833be1e97ecf1316a28e3222"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5866d659acc0024dcf2b7befc11a3c8bdebc469b6951175f75991dbd790dc089"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fa8be482cf18036d790c063f6d200bd42de4fe146e78e12d7c09cc8daa202bc9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "95417d85e75a54784602ca2cd988972212ed7211474f5144cb29035e5af597c0"
    sha256 cellar: :any,                 arm64_linux:       "e87ef426cb3b2d0721ceda6e06c31f3b3fc7f7218af9538bad5f91eed882857f"
    sha256 cellar: :any,                 x86_64_linux:      "2b5908b359d976c7bee9dec52096a4cc24158d4b47824490342af3034a2b5919"
  end

  depends_on "rust" => :build

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    read, write = IO.pipe

    # We need to capture both stdout and stderr from the listener process
    # the node ID is output to stderror and the listener data is output to stdout.
    with_test_process(bin/"dumbpipe", "listen", err: write, out: write) do
      sleep 10
      node_id = while read.wait_readable(1)
        line = read.gets
        break if line.nil?

        match = line.match(/dumbpipe connect (\w+)/)
        next if match.blank?

        break match[1]
      end.to_s
      refute_empty node_id, "No node ID found in listener output"

      sender_read, sender_write = IO.pipe
      with_test_process(bin/"dumbpipe", "connect", node_id, in: sender_read) do
        sender_write.puts "foobar"
        assert_match "foobar", read.gets
      end
    end
  end
end
