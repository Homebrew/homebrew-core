class Nono < Formula
  desc "Capability-based sandbox shell for AI agents with OS-enforced isolation"
  homepage "https://nono.sh"
  url "https://github.com/nolabs-ai/nono/archive/refs/tags/v0.83.0.tar.gz"
  sha256 "d9b86a4d0228b0a9810480ee09fe5344a623c6698eb48439102d21bf903f8551"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "091b0536f9e91f475790fc1fd531a05572b513b955bb0ce3ba19366632aa2988"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d909f4b1dfe46318eabe55ee9f426384c46474af75298dffeff8ae2e2c58ab27"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "004c86b7a57b4dbe1d6ce373f2d6d8a3a2a258a5c79788d4385fcedd10816b17"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3075c00901013c2db20c79b5dd4406700cc7ca9c53bafc08746c09d14eb8ff40"
    sha256 cellar: :any,                 arm64_linux:       "f2c737389c1769f3a2537051468a5d8c233a90bbbf8f4311c3b9ded45be69a6c"
    sha256 cellar: :any,                 x86_64_linux:      "786885d97e5b7814058b5de60ca9f72997b0279dbe0b3d8506d60e45503742dd"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "dbus"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/nono-cli")
    generate_completions_from_executable(bin/"nono", "completion", "--silent")
  end

  test do
    ENV["NONO_NO_UPDATE_CHECK"] = "1"

    assert_match version.to_s, shell_output("#{bin}/nono --version")

    other_dir = testpath/"other"
    other_file = other_dir/"allowed.txt"
    other_dir.mkpath
    other_file.write("nono")

    output = shell_output("#{bin}/nono --silent why --json --path #{other_file} --op write --allow #{other_dir}")
    assert_match "\"status\": \"allowed\"", output
    assert_match "\"reason\": \"granted_path\"", output
  end
end
