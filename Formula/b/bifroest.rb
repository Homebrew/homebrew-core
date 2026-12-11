class Bifroest < Formula
  desc "SSH server and gateway with single sign-on and session auditing"
  homepage "https://bifroest.engity.org/"
  url "https://github.com/engity-com/bifroest/releases/download/v1.1.5/bifroest-source-with-webui-bundle.tzst",
      using: :nounzip
  sha256 "bde5ee29402490e4ea10d36fdfbebaaa73cda8421ec31829fca03408f792afb1"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    # Upstream publishes the release before its source bundle is uploaded.
    strategy :github_releases do |json, regex|
      json.filter_map do |release|
        next if release["draft"] || release["prerelease"]
        next unless release["assets"]&.any? do |asset|
          asset["name"] == "bifroest-source-with-webui-bundle.tzst" && asset["state"] == "uploaded"
        end

        release["tag_name"]&.[](regex, 1)
      end
    end
  end

  depends_on "go" => :build
  depends_on "zstd" => :build

  on_linux do
    depends_on "linux-pam"
  end

  deny_network_access!

  def install
    # Homebrew does not recognize .tzst as a tar archive.
    system "tar", "--use-compress-program=unzstd", "-xf", "bifroest-source-with-webui-bundle.tzst"

    go = Formula["go"]
    goroot = go.opt_libexec
    # The offline builder needs the Go license alongside the toolchain.
    # Homebrew installs it above libexec, so stage it without modifying Go.
    unless (goroot/"LICENSE").file?
      goroot = buildpath/"goroot"
      goroot.install_symlink go.opt_libexec.children
      cp go.opt_prefix/"LICENSE", goroot
    end

    edition = OS.linux? ? "extended" : "generic"
    with_env(GOROOT: goroot, BIFROEST_SKIP_TOOL_VERSION_CHECKS: "1") do
      system "./build.sh", "--edition=#{edition}"
    end
    bin.install "var/dist/bifroest"
    pkgshare.install "var/dist/bifroest.third-party-notices.txt"
    pkgetc.install "contrib/configurations/on-host.yaml" => "configuration.yaml"

    if OS.linux?
      (pkgshare/"pam").install "contrib/packages/linux/pam-debian",
                               "contrib/packages/linux/pam-redhat",
                               "contrib/packages/linux/pam-archlinux"
    end
  end

  def caveats
    <<~EOS
      The service configuration is at #{pkgetc}/configuration.yaml.
      By default, SSH listens on port 22 on all interfaces and accepts logins for existing local accounts.
      Edit that file to change the listen address or authentication settings.
      Make sure port 22 is free before starting the service.

      For password authentication on Linux, review the profile for your distribution in
      #{opt_pkgshare}/pam and install it as /etc/pam.d/bifroest if one is not already configured.
      Without a working PAM profile, password login is unavailable. SSH key login is unaffected.
    EOS
  end

  service do
    run [opt_bin/"bifroest", "run", "--configuration=#{etc}/bifroest/configuration.yaml", "--log.colorMode=never"]
    require_root true
    keep_alive successful_exit: false
    log_path var/"log/bifroest.log"
    error_log_path var/"log/bifroest.log"
  end

  test do
    system bin/"bifroest", "key", "generate", "--identityFile", "id_ed25519", "--publicFile", "id_ed25519.pub"
    assert_match "-----BEGIN OPENSSH PRIVATE KEY-----", (testpath/"id_ed25519").read
    assert_match(/^ssh-ed25519 /, (testpath/"id_ed25519.pub").read)
  end
end
