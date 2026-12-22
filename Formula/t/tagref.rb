class Tagref < Formula
  desc "Refer to other locations in your codebase"
  homepage "https://github.com/stepchowfun/tagref"
  url "https://github.com/stepchowfun/tagref/archive/refs/tags/v1.14.1.tar.gz"
  sha256 "53dbab64d87eff0c774f049f3ccb0ee2f9548fbd2bd5f93f94a6d88591ed3bd0"
  license "MIT"

  bottle do
    manifest_sha256 "940583b748442ee2466c6c29a3f5f0289512e995a475f1d6ae56f10bff74bf7b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "561ce771f00f0324025233b4895a0ed500ec229b2d924ea8cd93ffa4b43b1ea1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a5a4fb12af1c83c9ad3d8b9fc8fbf84a81ec14214a60fd03e46064e13ad5c6c9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cb007bd20ec77400945764efb123b475cd41fa4eb167c4835ba111319086ad58"
    sha256 cellar: :any,                 arm64_linux:       "5bb349b4f9844e2a9433314c97b3ce3e86ca8af82433ec0afcf65110dc416d56"
    sha256 cellar: :any,                 x86_64_linux:      "fee444808e74ea43adf1764874f839114cc1deb416d35c6a392fbfc7a935b76d"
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
