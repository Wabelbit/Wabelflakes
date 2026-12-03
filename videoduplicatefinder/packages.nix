{
  self,
  inputs,
  ...
}: {
  perSystem = {pkgs, lib, ...}@args: let
    wabellib = import ../lib.nix args;
    src = inputs.videoduplicatefinder;
    pname = "videoduplicatefinder";
    projectFile = "./VideoDuplicateFinder.sln";
    dotnet-sdk = pkgs.dotnet-sdk_11;
    #dotnet-runtime = pkgs.dotnetCorePackages.runtime_11_0;
    version = "4.1.1";
    rev = "e2e163ee53f4250b7e91daf2d9149dda2ee97e06";
    shortrev = builtins.substring 0 7 rev;
    fullVersion = "${version}+git-${shortrev}";
  in {
    packages = {
      videoduplicatefinder = pkgs.buildDotnetModule {
        inherit projectFile dotnet-sdk pname src;
        version = fullVersion;
        nugetDeps = ./nix/deps.json;
        packNupkg = false;
        executables = ["VDF.GUI" "VDF.Web" "vdf-cli"];
        runtimeDeps = [pkgs.ffmpeg pkgs.zlib];
        buildInputs = [pkgs.ffmpeg pkgs.zlib];
        nativeBuildInputs = [pkgs.ffmpeg pkgs.git];
        enableParallelBuilding = false; # somehow parallel build causes random failures :(

        doCheck = true;
        disabledTests = [
          "VDF.Core.Tests.Chromaprint.FftServiceTests.Forward_PureSineWave_PeakAtExpectedBin"
          "VDF.Core.Tests.DriveScanPlannerTests.PartitionByDrive_GroupsCaseInsensitivelyAndKeepsStableOrder"
          "VDF.Core.Tests.DriveScanPlannerTests.Override_WinsAndSkipsTheProbe_KeyAndValueCaseInsensitive"
          "VDF.Core.Tests.DatabaseCountTests.CountsOnlyEntriesUnderTheFolder"
          "VDF.GUI.Tests.VersionConsistencyTests.BuiltAssemblyVersion_MatchesReleaseTag"
          "VDF.GUI.HeadlessTests.ContrastTests.Results_TheRowUnderThePointer_IsReadable"
          "VDF.GUI.HeadlessTests.ContrastTests.Results_TheRowUnderThePointer_IsReadable"
          "VDF.GUI.HeadlessTests.ContrastTests.Results_TheRowUnderThePointer_IsReadable"
          "VDF.GUI.HeadlessTests.ContrastTests.Results_TheRowUnderThePointer_IsReadable"
          "VDF.GUI.HeadlessTests.ContrastTests.Results_TheRowUnderThePointer_IsReadable"
          "VDF.GUI.HeadlessTests.ContrastTests.Results_TheRowUnderThePointer_IsReadable"
          "VDF.GUI.HeadlessTests.ContrastTests.Results_TheRowUnderThePointer_IsReadable"
          "VDF.GUI.HeadlessTests.ContrastTests.Results_TheRowUnderThePointer_IsReadable"
          "VDF.GUI.HeadlessTests.ContrastTests.Text_IsReadable_OnControlsUnderThePointer"
          "VDF.GUI.HeadlessTests.ContrastTests.Text_IsReadable_OnControlsUnderThePointer"
          "VDF.GUI.HeadlessTests.ContrastTests.Results_TheSelectedRow_IsReadable"
          "VDF.GUI.HeadlessTests.ContrastTests.Results_TheSelectedRow_IsReadable"
          "VDF.GUI.HeadlessTests.ContrastTests.Results_TheSelectedRow_IsReadable"
          "VDF.GUI.HeadlessTests.ContrastTests.Results_TheSelectedRow_IsReadable"
          "VDF.GUI.HeadlessTests.ContrastTests.Text_IsReadable"
          "VDF.GUI.HeadlessTests.ContrastTests.Text_IsReadable"
          "VDF.GUI.HeadlessTests.NativeFfmpegNoticeTests.Startup_NativeBindingNextToAnOlderFfmpeg_SaysSo"
          "VDF.Web.Tests.Components.ResultsPageTests.Metadata_ColumnCheckbox_SelectsTheFileOnThePage_AndEscCloses"
          # these tests have Windows paths hardcoded?!
          "VDF.GUI.Tests.DatabaseEditorRulesTests.Sort_BitrateReadsTheVideoStream"
          "VDF.GUI.Tests.DatabaseEditorRulesTests.Sort_FlagFirstPutsFlaggedEntriesOnTop_ThenBaseMode"
          "VDF.GUI.Tests.DatabaseEditorRulesTests.Sort_SizeLargestFirst_PathTiebreak"
          "VDF.Core.Tests.ClearCachedMediaDataTests.KeepsIdentityDataAndManualFlags"
          "VDF.Core.Tests.AI.FileEntryEmbeddingsTests.CurrentSchema_RoundTripsAndLoadsIntoEmbeddingsBuild"
          "VDF.GUI.Tests.MetadataCompareVMTests.Texts_ComeFromTheGivenTranslation"
          "VDF.GUI.Tests.MetadataCompareVMTests.RowsAreSpokenWithEveryFileAndWhichOneDiffers"
          "VDF.GUI.HeadlessTests.AccessibleNameTests.ResultsView_FolderLine_IsInTheTree_InFull"
          "VDF.GUI.HeadlessTests.AccessibleNameTests.ResultsView_RowsAnnounceTheFile_NotTheViewModelType"
          "VDF.GUI.HeadlessTests.AccessibleNameTests.ResultsView_CheckingARow_IsHeardOnTheRowThatHasFocus"
          "VDF.GUI.HeadlessTests.ComparerKeyboardTests.KeepingASide_IsSaid_NotOnlyShown"
        ];

        postInstall = ''
          install -Dm444 -T "$src/VDF.GUI/Assets/Linux/icon.png" "$out/share/icons/hicolor/256x256/apps/$pname.png"

          install -Dm555 -t "$out/share/applications" "${
            pkgs.makeDesktopItem {
              name = pname;
              desktopName = "Video Duplicate Finder";
              genericName = "Duplicate File Finder";
              comment = "Find duplicate video and image files based on visual similarity";
              exec = "VDF.GUI";
              icon = pname;
              type = "Application";
              categories = ["Utility" "FileManager"];
              keywords=["duplicate" "video" "image" "finder" "similarity"];
              startupNotify = true;
            }
          }/share/applications/$pname.desktop"
        '';

        meta = {
          homepage = "https://github.com/0x90d/videoduplicatefinder";
          description = "Video Duplicate Finder";
          license = lib.licenses.agpl3Only;
        };
      };
    };
    devShells = {
      videoduplicatefinder = pkgs.mkShell {
        inherit src;
        buildInputs = [dotnet-sdk pkgs.git pkgs.alejandra];
        shellHook = ''
          ${wabellib.devShells.commonSetup}

        '';
      };
      videoduplicatefinder_fetch-deps = pkgs.mkShell {
        inherit src;
        buildInputs = [dotnet-sdk pkgs.nuget-to-json];
        shellHook = ''
          OLDPWD=`pwd`
          ${wabellib.devShells.commonSetup}
          dotnet restore --packages out && \
          nuget-to-json out > deps.json && \
          dotnet build && \
          echo && echo "GENERATED: $TMPDIR/deps.json"
          cd "$OLDPWD"
          exit
        '';

      };

    };
  };
}
