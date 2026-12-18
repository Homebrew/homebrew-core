class Pup < Formula
  desc "CLI companion with 200+ commands across 33+ Datadog products"
  homepage "https://www.datadoghq.com"
  url "https://github.com/DataDog/pup/releases/download/v3.2.7/pup_3.2.7_source.tar.gz"
  sha256 "5af355c1e5112d54bb906193106e82e5fa89b0a41b700f2e84267bd522781030"
  license "Apache-2.0"
  head "https://github.com/DataDog/pup.git", branch: "main"

  bottle do
    manifest_sha256 "239eaf876af4b48f214732a187285d523adc9914a86ebb33244a917610245abe"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4da57557c1f766b18e815a9e28039bd9c138868d8b32894b7920a7c9c371a708"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a3402b7114e4708cd9cb937e951a1bb0832ac88ec75f301fafbedf4b9486ff5b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "abd5f51f1b222864472db5038aa77335c97c0a0c98f2f4206bc7b9d9622b47bb"
    sha256 cellar: :any,                 arm64_linux:       "3416a1086359d15fbcc555147ca08c75823ca4ecbc1ba8f76301c7c36a75aeb8"
    sha256 cellar: :any,                 x86_64_linux:      "a9addf6bf2cf7ecbe5d0f729a44badf9dedbc3ad5b37fd055f6ae64157198603"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "openssl@4"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"pup", "completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pup --version")
    assert_match "Use pup CLI or generate code", shell_output("#{bin}/pup skills list")
  end
end
