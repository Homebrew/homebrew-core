class Prek < Formula
  desc "Fast Git hook manager written in Rust, drop-in alternative to pre-commit"
  homepage "https://prek.j178.dev/"
  url "https://github.com/j178/prek/archive/refs/tags/v0.6.2.tar.gz"
  sha256 "d7bad395619f2234770a81f6b2a3b9f645da19a5cda732c12666f9ac075ed0ed"
  license "MIT"
  head "https://github.com/j178/prek.git", branch: "main"

  bottle do
    manifest_sha256 "e22ebf7c1627c084c66a56de7842b66b69c0a22704e2375784cb8a2630f33b5f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7bea98d8e72d6cc8a24054c48a0439248741b5278b3840df70e244ff4d72315d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "98177019327e5a8c5e01e09165792c6f7b619ba83eddf75ee7ebc0cd0d4ff21d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "61ab67a3c03de84e3972e5059f6a8ea0635a78b09c61825f4d7b3b319a68f300"
    sha256 cellar: :any,                 arm64_linux:       "3055993f68cbb41f643114fee4b01c352553d55c76dfca06f69d83944826d7f0"
    sha256 cellar: :any,                 x86_64_linux:      "0a0e0c7f71f2a5644c02d926d106da26e9a6a720acae05629d468a25fc0a7f6f"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["PREK_COMMIT_HASH"] = ENV["PREK_COMMIT_SHORT_HASH"] = tap.user
    ENV["PREK_COMMIT_DATE"] = time.strftime("%F")
    system "cargo", "install", *std_cargo_args(path: "crates/prek")
    generate_completions_from_executable(bin/"prek", shell_parameter_format: :clap)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/prek --version")

    output = shell_output("#{bin}/prek sample-config")
    assert_match "See https://prek.j178.dev for more information", output
  end
end
