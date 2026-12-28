class Xcodegen < Formula
  desc "Generate your Xcode project from a spec file and your folder structure"
  homepage "https://github.com/yonaskolb/XcodeGen"
  url "https://github.com/yonaskolb/XcodeGen/archive/refs/tags/2.49.1.tar.gz"
  sha256 "191adae3226625dffb78ffbad8a5cab4c974ece70e204e70ce9597b7e6258a8a"
  license "MIT"
  compatibility_version 1
  head "https://github.com/yonaskolb/XcodeGen.git", branch: "master"

  bottle do
    manifest_sha256 "c85cca5d2175e2531f7bf74c8a804c6bd931145473cc85f5b63ea53c9f62ed3c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8ddb4a526bcecce56489d315d8931a2cfa90c70fb9770ff553ce12411b665036"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "48098dd30491f87dee619129028383d1cc2cd203bb21c7e97d12715a32a77062"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "118005d5942cea9a1cb625c01ee0e87754592c226edff01b82f0bd6903c07b98"
  end

  depends_on xcode: ["15.3", :build]
  depends_on :macos

  uses_from_macos "swift"

  deny_network_access!

  def fetch
    # SwiftPM tries to apply its own sandbox, which cannot nest inside the
    # build sandbox; Homebrew's sandbox still confines the whole process.
    system "swift", "package", "resolve", "--disable-sandbox"
  end

  def install
    system "swift", "build", *std_swift_args
    bin.install ".build/release/#{name}"
    pkgshare.install "SettingPresets"
  end

  test do
    (testpath/"xcodegen.yml").write <<~YAML
      name: GeneratedProject
      options:
        bundleIdPrefix: com.project
      targets:
        TestProject:
          type: application
          platform: iOS
          sources: TestProject
    YAML
    (testpath/"TestProject").mkpath
    system bin/"xcodegen", "--spec", testpath/"xcodegen.yml"
    assert_path_exists testpath/"GeneratedProject.xcodeproj"
    assert_path_exists testpath/"GeneratedProject.xcodeproj/project.pbxproj"
    output = (testpath/"GeneratedProject.xcodeproj/project.pbxproj").read
    assert_match "name = TestProject", output
    assert_match "isa = PBXNativeTarget", output
  end
end
