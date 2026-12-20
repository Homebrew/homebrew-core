class Vsd < Formula
  desc "Download video streams over HTTP, DASH (.mpd), and HLS (.m3u8)"
  homepage "https://clitic.github.io/vsd/"
  url "https://github.com/clitic/vsd/archive/refs/tags/vsd-0.6.0.tar.gz"
  sha256 "59d70c8c61fcbea92ba923c4bcd97a971e62923bde6d402d797eae27f3cfe05a"
  license "MIT"
  head "https://github.com/clitic/vsd.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "b092a2980b1535ee18a402b6a5786fb2d048f61e60c5719ccf1c0866562d4a9d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "13e9cd63146d7b50ca43d790b210588753a48f59040096a919780b592412cbd8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8867e569b1e6d7ae36bcdc1e69ea44bed1c85fa5080c250cea7f871df96fe51f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "27dc1d14b87dd3f7de3868a3c58e5b10304c2af3baacbe460e0fd65cbbf39a54"
    sha256 cellar: :any,                 arm64_linux:       "ee06fe96f60751d92afff0b1f59ba6260f16d76c0220491bfa120c94e3f9241d"
    sha256 cellar: :any,                 x86_64_linux:      "04f3447588b2d30e0d974559e68ed4168af9fc1b09a8dd74030b16ab2b558b74"
  end

  depends_on "pkgconf" => :build
  depends_on "protobuf" => :build
  depends_on "rust" => :build
  depends_on "ffmpeg"

  on_linux do
    depends_on "openssl@4"
  end

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix if OS.linux?

    # Replace rustls + aws-lc with our preferred native TLS backend
    features = %w[license native-tls]

    system "cargo", "install", "--no-default-features", *std_cargo_args(path: "vsd", features:)
  end

  test do
    test_url = "http://maitv-vod.lab.eyevinn.technology/VINN.mp4/master.m3u8"
    output = testpath/"sample.mp4"

    system bin/"vsd", "save", test_url, "-o", output
    assert_path_exists output
    assert_predicate output.size, :positive?
  end
end
