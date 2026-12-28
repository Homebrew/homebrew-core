class SingBox < Formula
  desc "Universal proxy platform"
  homepage "https://sing-box.sagernet.org"
  url "https://github.com/SagerNet/sing-box/archive/refs/tags/v1.14.12.tar.gz"
  sha256 "ea288734cd179247ddf340053c51f67b3cab3fec9ef0cd5cc7a4ab16d81f2c12"
  license "GPL-3.0-or-later"
  head "https://github.com/SagerNet/sing-box.git", branch: "testing"

  bottle do
    manifest_sha256 "202c465ff38d67ddf1851869a18f6622d38e0c3769d8b8ed2390fb5cd4f6d040"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6b37ba8246429cc6e1e49d79aec95d4437a25b9f50a426fc9750f4137df0b08b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "55f286e20393db91e0721d0defc6be5492efa27c4b9dc199894c614a1492da6a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c28d51a3bd72c62fc8c5523071f949aa94bb38b3b73f046dc09473a372a7898e"
    sha256 cellar: :any,                 arm64_linux:       "578fc51785ae9684b596b809b89bb91d533efbc42da61877ac0bdd68de9ca191"
    sha256 cellar: :any,                 x86_64_linux:      "fca2def9743e03297dbdfaffa2693935e517cda72063d15d4097cae7c76c5f67"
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
