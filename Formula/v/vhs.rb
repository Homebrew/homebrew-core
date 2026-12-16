class Vhs < Formula
  desc "Your CLI home video recorder"
  homepage "https://github.com/charmbracelet/vhs"
  url "https://github.com/charmbracelet/vhs/archive/refs/tags/v2.0.1.tar.gz"
  sha256 "f7a3a1289b9b1c0d9484a35381397eedee0b0b32ed0ca1cf38f5419f5251af41"
  license "MIT"
  head "https://github.com/charmbracelet/vhs.git", branch: "main"

  bottle do
    manifest_sha256 "7cdf72734bc3f91102b1c2242abd3f61659fee4691494b04fc6b7c1e2ca303aa"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5862e71c588f669926c9c420ae03fe67eaf6c465e8fc3397ef498db38beb11b8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5862e71c588f669926c9c420ae03fe67eaf6c465e8fc3397ef498db38beb11b8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5862e71c588f669926c9c420ae03fe67eaf6c465e8fc3397ef498db38beb11b8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c126e05c4e16d8dc7be928bb196560014e0ee62c3109bf587289ae8b72622808"
    sha256 cellar: :any,                 x86_64_linux:      "ef9132d2d0500eafc66a760b7fede7d2da8d676cbfdbc10a806677771d9ae181"
  end

  depends_on "go" => :build
  depends_on "ffmpeg"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.Version=#{version}")

    (man1/"vhs.1").write Utils.safe_popen_read(bin/"vhs", "man")

    generate_completions_from_executable(bin/"vhs", shell_parameter_format: :cobra)
  end

  test do
    (testpath/"test.tape").write <<~TAPE
      Output test.gif
      Type "Foo Bar"
      Enter
      Sleep 1s
    TAPE

    system bin/"vhs", "validate", "test.tape"

    assert_match version.to_s, shell_output("#{bin}/vhs --version")
  end
end
