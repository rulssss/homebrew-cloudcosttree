class Cloudcosttree < Formula
  desc "Estimate AWS infrastructure costs in a hierarchical tree before you apply"
  homepage "https://cloudcosttree.com"
  # version is inferred from the release URL below (redundant to also set it
  # explicitly, per `brew audit`). :cannot_represent is Homebrew's own
  # documented way to mark a license no single SPDX id describes: the
  # official binary is the Apache-2.0 open-source core plus proprietary
  # CloudCostTree Roots features; see
  # https://github.com/rulssss/cloudcosttree/blob/main/LICENSE
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.44/cloudcosttree-darwin-arm64"
      sha256 "a028aefd1dad55746b51bacf05c7a92f05df91854da92430c04afe519f51f32c"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.44/cloudcosttree-darwin-amd64"
      sha256 "9e682d4cc8c991f9b692b8be662cd272f90b29367552a7ae315d078e850893eb"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.44/cloudcosttree-linux-arm64"
      sha256 "cecda81d050a5064448a7eab70e602e208becbc0a4ebd9a5e36872d9e0df8b35"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.44/cloudcosttree-linux-amd64"
      sha256 "16f2e82fbc8ac689f1ae45944ff0bbd4589b978310b9acb07171e191cc5f0dcd"
    end
  end

  # The bundled price catalog (see the main repo's README: "data/prices.json
  # travels with it, so a plain analyze/tree/diff run needs no AWS account").
  # Installed at bin/data/prices.json, alongside the binary -- DefaultPricesPath
  # (pkg/cost/catalog.go) checks <dir of the running executable>/data/prices.json
  # as its second-priority lookup, and Go's os.Executable() resolves through
  # Homebrew's opt/bin symlink to the real Cellar path, confirmed by testing
  # this exact layout locally before publishing. `brew audit` flags this as
  # "non-executable file in bin" -- a deliberate exception, not an oversight:
  # moving prices.json to the "correct" pkgshare location would mean the
  # binary can't find it without a wrapper script or an explicit --prices
  # flag on every invocation, defeating the whole "just works out of the
  # box" point of bundling it. This is a personal tap, not a homebrew-core
  # submission, so this style warning doesn't block anything.
  resource "prices" do
    url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.44/prices.json"
    sha256 "47a6729912db17fd0d4129fcb98023379244b33597ac957b3244b03bd11fb51e"
  end

  def install
    bin.install Dir["cloudcosttree-*"].first => "cloudcosttree"
    resource("prices").stage do
      (bin/"data").install "prices.json"
    end
  end

  test do
    system "#{bin}/cloudcosttree", "--help"
  end
end
