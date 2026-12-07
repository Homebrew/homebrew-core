class Firefoxpwa < Formula
  desc "Tool to install, manage and use Progressive Web Apps in Mozilla Firefox"
  homepage "https://pwasforfirefox.filips.si/"
  url "https://github.com/filips123/PWAsForFirefox/archive/refs/tags/v2.21.0.tar.gz"
  sha256 "de88cb61365d529c517de4fc41fe0e39a3635454b43ae9127ec936f9d6227b2d"
  license "MPL-2.0"
  head "https://github.com/filips123/PWAsForFirefox.git", branch: "main"

  bottle do
    manifest_sha256 "b04a52ddcd8136745b3080782355506f8ba26c76f2baa1a7ff623501fcf92593"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "094570e1cb571d9c87087beb0a8f61b5401ca55791b6dbddbc1bc9454a4a495c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "933e06e57aa94484c8bd46a5ad2d6926c8dd455fe4637af7cc8baef95b228967"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3a9e3f61e7c5f6020d7bea93389cc5342ad07fca0bc23afae646caed3dcd860d"
    sha256 cellar: :any,                 arm64_linux:       "1306c68723441a388781a847f46c88f0bdd9526930c7898dd73d50efb5267323"
    sha256 cellar: :any,                 x86_64_linux:      "80c06513c947a2d106424d893f5672563da6643d4b1ab019a5ffed8ea6b34be7"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "bzip2" # not used on macOS
    depends_on "openssl@4"
  end

  deny_network_access!

  def fetch
    cd "native" do
      system "cargo", "fetch", *std_cargo_fetch_args
    end
  end

  def install
    cd "native"

    # Prepare the project to work with Homebrew
    ENV["FFPWA_EXECUTABLES"] = opt_bin
    ENV["FFPWA_SYSDATA"] = opt_share
    system "bash", "./packages/brew/configure.sh", version.to_s, opt_bin, opt_libexec

    # Build and install the project
    system "cargo", "install", *std_cargo_args

    # Install all files
    libexec.install bin/"firefoxpwa-connector"
    share.install "manifests/brew.json" => "firefoxpwa.json"
    share.install "userchrome/"
    bash_completion.install "target/release/completions/firefoxpwa.bash" => "firefoxpwa"
    fish_completion.install "target/release/completions/firefoxpwa.fish"
    zsh_completion.install "target/release/completions/_firefoxpwa"
  end

  def caveats
    filename = "firefoxpwa.json"

    source = opt_share
    destination = "/Library/Application Support/Mozilla/NativeMessagingHosts"

    on_linux do
      destination = "/usr/lib/mozilla/native-messaging-hosts"
    end

    <<~EOS
      To use the browser extension, manually link the app manifest with:
        sudo mkdir -p "#{destination}"
        sudo ln -sf "#{source}/#{filename}" "#{destination}/#{filename}"
    EOS
  end

  test do
    assert_match "firefoxpwa #{version}", shell_output("#{bin}/firefoxpwa --version")

    # Test launching non-existing site which should fail
    output = shell_output("#{bin}/firefoxpwa site launch 00000000000000000000000000 2>&1", 1)
    assert_includes output, "Web app does not exist"
  end
end
