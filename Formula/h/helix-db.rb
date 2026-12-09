class HelixDb < Formula
  desc "Open-source graph-vector database built from scratch in Rust"
  homepage "https://helix-db.com"
  url "https://github.com/HelixDB/helix-db/archive/refs/tags/v3.10.0.tar.gz"
  sha256 "248d6b440421f5ac7bb70ae1871e741a0534afec0159f2fcaac7f0380aed569e"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "389ed7d89cc8663566525f3f240da9d95e551db69288c7ecc3f2ffe8bc427535"
    sha256 arm64_golden_gate: "b26ef5960e0c45e5be45e757b143e9dfc5b141cac1f41856dfaa80742ce6b493"
    sha256 arm64_tahoe:       "55a513da3d40ca78749f1a20ac93e771f334ae0d2d48e19a3662eef026e06de6"
    sha256 arm64_sequoia:     "6ccabcf9e5ed8f7ca5b79acf2e09bc4ff574af6b97282a5b113bd005ed7fbc5e"
    sha256 arm64_linux:       "5ddc5f799920e120ae94e0778ab69efee8e4e24e8b16f74c4d5056d5e413da9c"
    sha256 x86_64_linux:      "01a507069b38ab8ad37abb19f2cbb26e37f674a9e7d94447184d25b6dc009988"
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
