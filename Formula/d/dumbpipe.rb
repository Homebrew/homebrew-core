class Dumbpipe < Formula
  desc "Unix pipes between devices"
  homepage "https://dumbpipe.dev"
  url "https://github.com/n0-computer/dumbpipe/archive/refs/tags/v0.40.3.tar.gz"
  sha256 "baa87aaff7613602e7b6f8367d65880a551883b94d042ef37fddbcc325ae5876"
  license any_of: ["MIT", "Apache-2.0"]

  bottle do
    manifest_sha256 "104925de64c1296d4a31c95082e5f686a809f7cc8fe369b8d6546293272eb64c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "116a89ebea8dae13f63f3a6ff5897a2ca6fc012d7e70db13b2960601a58a394f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7f4797df41e3e0335fe2137e21e35916a9d3a4f90c270f4b2be5e4e8e88b4bff"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1dc15a0c689c9a4933957ccbe497cda3c5c3b648a4121c431953b1b288baa4e4"
    sha256 cellar: :any,                 arm64_linux:       "1306181d695f193fc432c1db761f798f7a7163675332d8215a46587cd0c212ed"
    sha256 cellar: :any,                 x86_64_linux:      "49660c365d1afb39fd7c6d360e4a24f5f905dace02955927617130f86070e604"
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
