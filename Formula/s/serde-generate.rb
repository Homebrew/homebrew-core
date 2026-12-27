class SerdeGenerate < Formula
  desc "Tool to generate (de)serialization code in multiple languages"
  homepage "https://github.com/serde-tools/serde-reflection"
  url "https://static.crates.io/crates/serde-generate-bin/serde-generate-bin-0.11.0.crate"
  sha256 "0ad0c5824a679dd0c5ac23739deff0c516cffec0186dfc62662ba93004efc262"
  license any_of: ["MIT", "Apache-2.0"]

  bottle do
    manifest_sha256 "2da86496b87f41cca567b24a40c1e35c75bd8c8d5111111a7620d0a04d85347f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d20bee1739b9a00dbfa3c82c689829ee2903ffa642083877461cf64b8861694f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7e288bd082b621d17496900be777cbbc65e23eef4026060fe2d2ad24dc574392"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c4a978e7e3dd595625c8b4e30a76ff74ad0af2b34500a472626d89bd8baef01d"
    sha256 cellar: :any,                 arm64_linux:       "c81dea6451bef6f5acf2ed6036c5295780defbbc6b180b8047dc905280214538"
    sha256 cellar: :any,                 x86_64_linux:      "5719bb892fb774f6b1f1d27486579aeb6bb8c8d3c0d4f3eeec73ba8b02db7a61"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    (testpath/"schema.yaml").write <<~YAML
      ---
      Point:
        STRUCT:
          - x: F64
          - y: F64
    YAML

    generated_dir = testpath/"generated"
    system bin/"serdegen",
           "--language", "rust",
           "--target-source-dir", generated_dir,
           "--module-name", "generated_types",
           testpath/"schema.yaml"

    assert_path_exists generated_dir/"generated_types/src/lib.rs"
  end
end
