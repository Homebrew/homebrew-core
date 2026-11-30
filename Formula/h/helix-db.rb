class HelixDb < Formula
  desc "Open-source graph-vector database built from scratch in Rust"
  homepage "https://helix-db.com"
  url "https://github.com/HelixDB/helix-db/archive/refs/tags/v3.8.0.tar.gz"
  sha256 "8a4a326ad335e1f17d263487f1bf8437988eadb564ea6ce8fc6f66fdd7a7b362"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "b2fafcc591cb3e113231ff2045a5cd71caa5be6c2f491979fb06b80e6070115f"
    sha256 arm64_golden_gate: "d1a36a1c299d39c1a03cf524da1933938f80968b59a4f4efddf8f08ea94b28c3"
    sha256 arm64_tahoe:       "c1b6e4ba5115a1e99e05d14423c1b7281b99c1b11b7688d425884e0a5af4d87f"
    sha256 arm64_sequoia:     "168b3d5ef02bf6122dcf913b2137e1e7b3fdb53c64cd53f7ce290461dce128f9"
    sha256 arm64_linux:       "52d05b2cb514b887e8c0e0a8a37af160c58c1311ca65067f808cacb2bdfd0df5"
    sha256 x86_64_linux:      "cdcca2f543c678fa661ee5f04c94b3abb530e9a8a222f4db8809e04525520d14"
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
