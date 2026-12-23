class SingBox < Formula
  desc "Universal proxy platform"
  homepage "https://sing-box.sagernet.org"
  url "https://github.com/SagerNet/sing-box/archive/refs/tags/v1.14.11.tar.gz"
  sha256 "908c737fe93e1c30c68ab3603cb0967db2b29f87027c072ca5fc26ca607336be"
  license "GPL-3.0-or-later"
  head "https://github.com/SagerNet/sing-box.git", branch: "testing"

  bottle do
    manifest_sha256 "2c07ec5fb93e0d0511975d0312eba210129b76beefa79af079aad37a8910eb94"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bae6c973be9e92d37078cf70d79df82126c4f47c02aabc76a1d145a5d2cb0f1b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "de0b7b1bce31fc5eb8597f9e302fe0d203e033ec546e8a38339e3d76ff3a0ec2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6a848c593100d48030b4946e9d6c74bdd053af6fd654cfdcefbddd2834ee4f60"
    sha256 cellar: :any,                 arm64_linux:       "65ebf4fd9f2bd5a8f4af5cc13017fa7a359b16f721b0b24b8c78b247a97a5bef"
    sha256 cellar: :any,                 x86_64_linux:      "6dbc6ae2031f477bf440368d8a1871dbfcb95ceec1206cada30c02a0a2eda963"
  end

  # TODO: unpin go@1.26 when sing-box supports go 1.27
  # ref: https://github.com/SagerNet/sing-box/pull/4182
  depends_on "go@1.26" => :build
  depends_on "llvm" => :build
  depends_on "ninja" => :build
  depends_on "python@3.15" => :build # extract_histograms.py fails with macOS python

  on_macos do
    depends_on xcode: :build # for xcodebuild
  end

  on_linux do
    depends_on "lld" => :build
  end

  resource "cronet-go" do
    # Using git checkout for submodules
    # Upstream pins a commit on the force-pushed `go` branch, so use the `main` commit it was built from
    url "https://github.com/sagernet/cronet-go.git",
        revision: "e265295f7be0bc2209ec36078028667e6b9c217e"
    version "e265295f7be0bc2209ec36078028667e6b9c217e"

    livecheck do
      url "https://raw.githubusercontent.com/SagerNet/sing-box/v#{LATEST_VERSION}/.github/CRONET_GO_VERSION"
      regex(/^\h+$/i)
      strategy :page_match do |page, regex|
        go_branch_commit = page[regex]
        next if go_branch_commit.blank?

        commits_url = "https://api.github.com/repos/sagernet/cronet-go/commits?sha=#{go_branch_commit}&per_page=5"
        commits_page = Homebrew::Livecheck::Strategy.page_content(commits_url)[:content]
        next if commits_page.blank?

        JSON.parse(commits_page).each_cons(2).filter_map do |commit, parent|
          parent["sha"] if commit.dig("commit", "message").start_with?("Build from ")
        end
      end
    end

    # Avoid downloading pre-built Clang. Based on Arch Linux patch, which is based on nixpkgs patch
    # https://gitlab.archlinux.org/archlinux/packaging/packages/sing-box/-/blob/main/0001-build-use-the-system-toolchain.patch
    # Also disable lld on macOS for similar linking failures as V8 formula.
    patch do
      file "Patches/sing-box/cronet-go.diff"
      type :unofficial
    end
  end

  resource "gn" do
    url "https://gn.googlesource.com/gn.git",
        revision: "150a9d6ba0aa7f407aa4feeabc5f03ce9aa7e04b"
    version "150a9d6ba0aa7f407aa4feeabc5f03ce9aa7e04b"

    livecheck do
      url "https://raw.githubusercontent.com/SagerNet/sing-box/v#{LATEST_VERSION}/.github/CRONET_GO_VERSION"
      regex(/["']gn_version["']:\s*["']git_revision:(\h+)["']/i)
      strategy :page_match do |page, regex|
        cronet_go_version = page[/^\h+$/i]
        next if cronet_go_version.blank?

        cronet_go_url = "https://api.github.com/repos/sagernet/cronet-go/contents/naiveproxy?ref=#{cronet_go_version}"
        naiveproxy_submodule = Homebrew::Livecheck::Strategy.page_content(cronet_go_url)[:content]
        next if naiveproxy_submodule.blank?

        naiveproxy_commit = JSON.parse(naiveproxy_submodule)["sha"]
        deps_url = "https://raw.githubusercontent.com/SagerNet/naiveproxy/#{naiveproxy_commit}/src/DEPS"
        deps_page = Homebrew::Livecheck::Strategy.page_content(deps_url)[:content]
        next if deps_page.blank?

        deps_page.scan(regex).flatten
      end
    end
  end

  allow_network_access! :build

  def install
    resource("cronet-go").stage("cronet-go")
    resource("gn").stage("cronet-go/naiveproxy/src/gn")

    # Source build libcronet.a and replace cronet-go to use it
    arch = Hardware::CPU.intel? ? "amd64" : Hardware::CPU.arch.to_s
    target = "#{OS.kernel_name.downcase}/#{arch}"
    libdir = "lib/#{target.tr("/", "_")}"
    cd "cronet-go/naiveproxy/src/gn" do
      system "python3", "build/gen.py"
      system "ninja", "-C", "out/", "gn"
    end
    cd "cronet-go" do
      system "go", "run", "./cmd/build-naive", "--target=#{target}", "build"
      system "go", "run", "./cmd/build-naive", "--target=#{target}", "package"
    end
    system "go", "mod", "edit", "-replace", "github.com/sagernet/cronet-go=./cronet-go"
    system "go", "mod", "edit", "-replace", "github.com/sagernet/cronet-go/#{libdir}=./cronet-go/#{libdir}"

    if OS.linux?
      # CGO is needed for cronet-go to link libcronet.a
      ENV["CGO_ENABLED"] = "1"
      ENV.append "CGO_LDFLAGS", "-fuse-ld=lld"
    end

    tags = File.read("release/DEFAULT_BUILD_TAGS").strip.split(",")
    ldflags_shared = File.read("release/LDFLAGS").strip
    ldflags = "-X github.com/sagernet/sing-box/constant.Version=#{version} #{ldflags_shared} -buildid="
    system "go", "build", *std_go_args(ldflags:, tags:), "./cmd/sing-box"
    generate_completions_from_executable(bin/"sing-box", shell_parameter_format: :cobra)
  end

  service do
    run [opt_bin/"sing-box", "run", "--config", etc/"sing-box/config.json", "--directory", var/"lib/sing-box"]
    run_type :immediate
    keep_alive true
  end

  test do
    rules = [{ "domain" => "example.com", "ip_cidr" => "192.0.2.0/24" }]
    (testpath/"rules.json").write JSON.generate({ "version" => 2, "rules" => rules })

    system bin/"sing-box", "rule-set", "compile", "rules.json", "--output", "rules.srs"
    assert_equal "SRS", (testpath/"rules.srs").binread(3)
    system bin/"sing-box", "rule-set", "decompile", "rules.srs", "--output", "roundtrip.json"
    assert_equal rules, JSON.parse((testpath/"roundtrip.json").read)["rules"]
  end
end
