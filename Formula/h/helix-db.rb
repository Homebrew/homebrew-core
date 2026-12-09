class HelixDb < Formula
  desc "Open-source graph-vector database built from scratch in Rust"
  homepage "https://helix-db.com"
  url "https://github.com/HelixDB/helix-db/archive/refs/tags/v3.10.0.tar.gz"
  sha256 "248d6b440421f5ac7bb70ae1871e741a0534afec0159f2fcaac7f0380aed569e"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "62b2973a36a5e6ee329bd7a34b5a6deae99379f3fa39b8c919eceee1d145b7fa"
    sha256 arm64_golden_gate: "38501ce8385ea27a0adda4f0676422dd15ed983b98f7fc62f38c19e086d682a6"
    sha256 arm64_tahoe:       "d7ffc5f821db7967115b230e00b002946aef271b032e95f58bde3d9728557418"
    sha256 arm64_sequoia:     "cdf5a0c7240ab6363ec55ebd17836b99b1a6eabd65d58c5a4afe93e58257c3f7"
    sha256 arm64_linux:       "7926a51513f9c92c5f1d749b11980d4eb90960333042e6412bd0b2b6a4599e30"
    sha256 x86_64_linux:      "92271c96db1d1fb9d6161e90c4e35878fd7c2e8e9ee5db946bdb11fd72a46645"
  end

  depends_on "rust"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/cli")
  end

  test do
    project = testpath.to_s.split("/").last
    assert_match "Initialized #{project}", shell_output("#{bin}/helix init 2>&1")

    assert_path_exists testpath/"helix.toml"

    assert_match "Added test", shell_output("#{bin}/helix add local --name test 2>&1")
    assert_match "already exists in helix.toml", shell_output("#{bin}/helix add local --name test 2>&1", 1)

    assert_match "helix.toml already exists in #{testpath}", shell_output("#{bin}/helix init 2>&1", 1)
  end
end
