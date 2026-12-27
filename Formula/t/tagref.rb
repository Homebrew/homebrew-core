class Tagref < Formula
  desc "Refer to other locations in your codebase"
  homepage "https://github.com/stepchowfun/tagref"
  url "https://github.com/stepchowfun/tagref/archive/refs/tags/v1.14.1.tar.gz"
  sha256 "53dbab64d87eff0c774f049f3ccb0ee2f9548fbd2bd5f93f94a6d88591ed3bd0"
  license "MIT"

  bottle do
    rebuild 1
    manifest_sha256 "c7c14d52f3ccff77e40862a0f08828afd70d92b948d9ab5feaaf179791bd1e4f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c1edab561752768bf302c081a5e99ac3b1f1b2ccb2e326df6cd192f312113443"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ea6bf49e40377729b2f4ab7c20aac3944500237dcb8808c35089a4beb108627a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "73ad6d453c0453f9cdc4eb076ba95d453da804e7058b83ff140ec7cc1ca76081"
    sha256 cellar: :any,                 arm64_linux:       "2b71a66ebe7b26c02efb7b4aebfbaf3f3e0b3db331fc73a30c9fabba222bf039"
    sha256 cellar: :any,                 x86_64_linux:      "570727ced9d07690f113d89cbd4325ff03b9f6adb633b0a8875645bf657375ff"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    man1.install "man/tagref.1"
  end

  test do
    (testpath/"file-1.txt").write <<~EOS
      Here's a reference to the tag below: [ref:foo]
      Here's a reference to a tag in another file: [ref:bar]
      Here's a tag: [tag:foo]
    EOS

    (testpath/"file-2.txt").write <<~EOS
      Here's a tag: [tag:bar]
    EOS

    ENV["NO_COLOR"] = "true"
    output = shell_output("#{bin}/tagref 2>&1")
    assert_match(
      "2 tags, 0 group members, 2 references, 0 file references, and 0 directory references",
      output,
      "Tagref did not find all the tags.",
    )

    (testpath/"file-3.txt").write <<~EOS
      Here's a reference to a non-existent tag: [ref:baz]
    EOS

    output = shell_output("#{bin}/tagref 2>&1", 1)
    assert_match(
      "No tag or group found for [ref:baz] @ file-3.txt:1.",
      output,
      "Tagref did not complain about a missing tag.",
    )
  end
end
