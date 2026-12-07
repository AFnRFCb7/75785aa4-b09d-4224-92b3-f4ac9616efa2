{
    inputs = { } ;
    outputs =
        { self } :
            {
                lib =
                    { input , output } :
                        let
                            check =
                                system : runNixOSTest : { ensemble , exit-code , expected-output } : { arguments , standard-input } @runtime :
                                    runNixOSTest
                                        {
                                            name = "check" ;
                                            nodes.client =
                                                { config , lib , pkgs , ... } :
                                                    {
                                                        config.environment.systemPackages =
                                                            [
                                                                (
                                                                    pkgs.writeShellApplication
                                                                        {
                                                                            name = "check" ;
                                                                            runtimeInputs = [ config.setup config.specification config.verification pkgs.coreutils pkgs.diffutils pkgs.jq ] ;
                                                                            text =
                                                                                ''
                                                                                    STANDARD_ERROR_FILE="$( mktemp --suffix ".standard-error" )"
                                                                                    STANDARD_OUTPUT_FILE="$( mktemp --suffix ".standard-output.json" )"
                                                                                    WORKING_DIRECTORY="$( mktemp --suffix ".work" --directory )"
                                                                                    trap 'rm --recursive --force "$WORKING_DIRECTORY"' EXIT
                                                                                    cd "$WORKING_DIRECTORY"
                                                                                    setup
                                                                                    if specification ${ lib.escapeShellArgs runtime.arguments } ${ if builtins.typeOf runtime.standard-input == "null" then "" else "< ${ builtins.toFile "standard-input" ( builtins.toString runtime.standard-input ) }" } > "$STANDARD_OUTPUT_FILE" 2> "$STANDARD_ERROR_FILE"
                                                                                    then
                                                                                        EXIT_CODE="$?"
                                                                                    else
                                                                                        EXIT_CODE="$?"
                                                                                    fi
                                                                                    if [[ -s "$STANDARD_ERROR_FILE" ]]
                                                                                    then
                                                                                        echo standard error was emitted >&2
                                                                                        exit 9
                                                                                    fi
                                                                                    if [[ "$EXIT_CODE" != "${ builtins.toString exit-code }" ]]
                                                                                    then
                                                                                        echo wrong exit code >&2
                                                                                        exit 9
                                                                                    fi
                                                                                    COMPACT_OUTPUT_FILE="$( mktemp --suffix ".imploded-output.json" )"
                                                                                    jq --compact-output --sort-keys 'del(.after, .before, .elapsed)' "$STANDARD_OUTPUT_FILE" > "$COMPACT_OUTPUT_FILE"
                                                                                    EXPECTED_OUTPUT_FILE="$( mktemp --suffix ".expected-output.json" )"
                                                                                    jq --compact-output --sort-keys '.' ${ builtins.toFile "expected.json" expected-output } > "$EXPECTED_OUTPUT_FILE"
                                                                                    if ! diff --unified "$EXPECTED_OUTPUT_FILE" "$COMPACT_OUTPUT_FILE"
                                                                                    then
                                                                                        echo wrong output >&2
                                                                                        exit 9
                                                                                    fi
                                                                                    verification
                                                                                '' ;
                                                                        }
                                                                )
                                                            ] ;
                                                        imports = [ ensemble implementation ] ;
                                                    } ;
                                            testScript =
                                                ''
                                                    client.wait_for_unit("multi-user.target")
                                                    client.succeed("check")
                                                '' ;
                                        } ;
                            implementation =
                                { pkgs , lib , config , ... } @module :
                                    let
                                        identified = input module ;
                                        in
                                            with identified ;
                                                {
                                                    config.write-shell-json-application =
                                                        { name , output , runtimeInputs , text } :
                                                            pkgs.writeShellApplication
                                                                {
                                                                    name = name ;
                                                                    runtimeInputs =
                                                                        [
                                                                            pkgs.bash
                                                                            pkgs.coreutils
                                                                            pkgs.jq
                                                                            (
                                                                                pkgs.writeShellApplication
                                                                                    {
                                                                                        name = "json" ;
                                                                                        runtimeInputs = [ pkgs.jq ] ;
                                                                                        text =
                                                                                            ''
                                                                                                : "${ "$" }{AFTER:?AFTER must be exported}"
                                                                                                : "${ "$" }{BEFORE:?BEFORE must be exported}"
                                                                                                : "${ "$" }{COMMAND:?COMMAND must be exported}"
                                                                                                : "${ "$" }{ELAPSED:?ELAPSED must be exported}"
                                                                                                : "${ "$" }{EXIT_CODE:?EXIT_CODE must be exported}"
                                                                                                : "${ "$" }{EXPORTS_JSON:?EXPORTS_JSON must be exported}"
                                                                                                : "${ "$" }{STANDARD_ERROR_FILE:?STANDARD_ERROR_FILE must be exported}"
                                                                                                : "${ "$" }{STANDARD_OUTPUT_FILE:?STANDARD_OUTPUT_FILE must be exported}"
                                                                                                if [[ -s "$STANDARD_OUTPUT_FILE" ]]
                                                                                                then
                                                                                                    STANDARD_OUTPUT="$( jq --sort-keys '.' "$STANDARD_OUTPUT_FILE" )"
                                                                                                else
                                                                                                    STANDARD_OUTPUT='null'
                                                                                                fi
                                                                                                jq \
                                                                                                    --null-input \
                                                                                                    --sort-keys \
                                                                                                    --argjson AFTER "$AFTER" \
                                                                                                    --argjson BEFORE "$BEFORE" \
                                                                                                    --argjson ELAPSED "$ELAPSED" \
                                                                                                    --argjson EXIT_CODE "$EXIT_CODE" \
                                                                                                    --argjson EXPORTS "$EXPORTS_JSON" \
                                                                                                    --arg NAME ${ lib.escapeShellArg name } \
                                                                                                    --arg OUTPUT "${ if output then "text" else "json" }" \
                                                                                                    --rawfile STANDARD_ERROR "$STANDARD_ERROR_FILE" \
                                                                                                    --argjson STANDARD_OUTPUT "$STANDARD_OUTPUT" \
                                                                                                    --arg TEXT ${ lib.escapeShellArg text } \
                                                                                                    '{
                                                                                                        "after" : $AFTER ,
                                                                                                        "before" : $BEFORE ,
                                                                                                        "exit-code" : $EXIT_CODE ,
                                                                                                        "elapsed" : $ELAPSED ,
                                                                                                        "exports" : $EXPORTS ,
                                                                                                        "name" : $NAME ,
                                                                                                        "output" : $OUTPUT ,
                                                                                                        "standard-error" : $STANDARD_ERROR ,
                                                                                                        "standard-output" : $STANDARD_OUTPUT ,
                                                                                                        "text" : $TEXT
                                                                                                    }'
                                                                                            '' ;
                                                                                    }
                                                                            )
                                                                            (
                                                                                pkgs.writeShellApplication
                                                                                    {
                                                                                        name = "text" ;
                                                                                        runtimeInputs = [ pkgs.jq ] ;
                                                                                        text =
                                                                                            ''
                                                                                                : "${ "$" }{AFTER:?AFTER must be exported}"
                                                                                                : "${ "$" }{BEFORE:?BEFORE must be exported}"
                                                                                                : "${ "$" }{COMMAND:?COMMAND must be exported}"
                                                                                                : "${ "$" }{ELAPSED:?ELAPSED must be exported}"
                                                                                                : "${ "$" }{EXIT_CODE:?EXIT_CODE must be exported}"
                                                                                                : "${ "$" }{EXPORTS_JSON:?EXPORTS_JSON must be exported}"
                                                                                                : "${ "$" }{STANDARD_ERROR_FILE:?STANDARD_ERROR_FILE must be exported}"
                                                                                                : "${ "$" }{STANDARD_OUTPUT_FILE:?STANDARD_OUTPUT_FILE must be exported}"
                                                                                                jq \
                                                                                                    --null-input \
                                                                                                    --sort-keys \
                                                                                                    --argjson AFTER "$AFTER" \
                                                                                                    --argjson BEFORE "$BEFORE" \
                                                                                                    --argjson ELAPSED "$ELAPSED" \
                                                                                                    --argjson EXIT_CODE "$EXIT_CODE" \
                                                                                                    --argjson EXPORTS "$EXPORTS_JSON" \
                                                                                                    --arg NAME ${ lib.escapeShellArg name } \
                                                                                                    --arg OUTPUT "${ if output then "text" else "json" }" \
                                                                                                    --rawfile STANDARD_ERROR "$STANDARD_ERROR_FILE" \
                                                                                                    --rawfile STANDARD_OUTPUT "$STANDARD_OUTPUT_FILE" \
                                                                                                    --arg TEXT ${ lib.escapeShellArg text } \
                                                                                                    '{
                                                                                                        "after" : $AFTER ,
                                                                                                        "before" : $BEFORE ,
                                                                                                        "exit-code" : $EXIT_CODE ,
                                                                                                        "elapsed" : $ELAPSED ,
                                                                                                        "exports" : $EXPORTS ,
                                                                                                        "name" : $NAME ,
                                                                                                        "output" : $OUTPUT ,
                                                                                                        "standard-error" : $STANDARD_ERROR ,
                                                                                                        "standard-output" : $STANDARD_OUTPUT ,
                                                                                                        "text" : $TEXT
                                                                                                    }'
                                                                                            '' ;
                                                                                    }
                                                                            )
                                                                        ] ;
                                                                    text =
                                                                        ''
                                                                            exports=()
                                                                            while [[ "$#" -gt 0 ]]
                                                                            do
                                                                                case "$1" in
                                                                                    --export)
                                                                                        if [[ "$#" -lt 3 ]]
                                                                                        then
                                                                                            exit 9
                                                                                        fi
                                                                                        NAME="$2"
                                                                                        VALUE="$3"
                                                                                        exports+=( "$NAME=$VALUE" )
                                                                                        shift 3
                                                                                        ;;
                                                                                    *)
                                                                                        exit 9
                                                                                        ;;
                                                                                esac
                                                                            done
                                                                            COMMAND="${ pkgs.writeShellApplication { name = "command" ; runtimeInputs = runtimeInputs ; text = text ; } }/bin/command" ;
                                                                            export COMMAND
                                                                            EXIT_CODE=0
                                                                            EXPORTS_JSON="$( jq --null-input --sort-keys --args '$ARGS.positional | map(capture("^(?<name>[^=]+)=(?<value>.*)$") | { (.name) : .value } ) | add // {}' "${ "$" }{exports[@]}" )"
                                                                            export EXPORTS_JSON
                                                                            TEMPORARY_DIRECTORY="$( mktemp --suffix ".execute" --directory )"
                                                                            trap 'rm --recursive --force "$TEMPORARY_DIRECTORY"' EXIT
                                                                            BEFORE="$( date +%s )"
                                                                            export BEFORE
                                                                            STANDARD_ERROR_FILE="$TEMPORARY_DIRECTORY/standard-error"
                                                                            export STANDARD_ERROR_FILE
                                                                            STANDARD_OUTPUT_FILE="$TEMPORARY_DIRECTORY/standard-output"
                                                                            export STANDARD_OUTPUT_FILE
                                                                            for EXPORT in "${ "$" }{exports[@]}"
                                                                            do
                                                                                # shellcheck disable=SC2163
                                                                                export "$EXPORT"
                                                                            done
                                                                            if bash -c "$COMMAND" > "$STANDARD_OUTPUT_FILE" 2> "$STANDARD_ERROR_FILE"
                                                                            then
                                                                                EXIT_CODE="$?"
                                                                            else
                                                                                EXIT_CODE="$?"
                                                                            fi
                                                                            export EXIT_CODE
                                                                            AFTER="$( date +%s )"
                                                                            export AFTER
                                                                            ELAPSED=$(( AFTER - BEFORE ))
                                                                            export ELAPSED
                                                                            ${ if output then "text" else "json" }
                                                                            exit "$EXIT_CODE"
                                                                        '' ;
                                                                } ;
                                                    options.write-shell-json-application = lib.mkOption { type = lib.types.functionTo lib.types.package ; } ;
                                                } ;
                            in
                                {
                                    check = check ;
                                    checks =
                                        system : runNixOSTest :
                                            {
                                                fail =
                                                    let
                                                        name = "foobar" ;
                                                        text =
                                                            ''
                                                                echo -n "$1"
                                                                echo -n "$2" >&2
                                                                cat
                                                                echo -n 123 >> 158
                                                                exit "$3"
                                                            '' ;
                                                        in
                                                            check
                                                                system
                                                                runNixOSTest
                                                                {
                                                                    ensemble =
                                                                        { config , lib , pkgs , ... } :
                                                                            {
                                                                                config =
                                                                                    {
                                                                                        setup =
                                                                                            pkgs.writeShellApplication
                                                                                                {
                                                                                                    name = "setup" ;
                                                                                                    runtimeInputs = [ pkgs.coreutils ] ;
                                                                                                    text =
                                                                                                        ''
                                                                                                            echo 144 > 158
                                                                                                        '' ;
                                                                                                } ;
                                                                                        specification = config.write-shell-json-application { name = name ; output = true ; runtimeInputs = [ pkgs.coreutils ] ; text = text ; } ;
                                                                                        verification =
                                                                                            pkgs.writeShellApplication
                                                                                                {
                                                                                                    name = "verification" ;
                                                                                                    runtimeInputs = [ pkgs.coreutils ] ;
                                                                                                    text =
                                                                                                        ''
                                                                                                            VERIFY="$( cat 158 )"
                                                                                                            if [[ "$VERIFY" != "144123" ]]
                                                                                                            then
                                                                                                                echo failed to verify
                                                                                                                exit 9
                                                                                                            fi
                                                                                                        '' ;
                                                                                                } ;
                                                                                    } ;
                                                                                options =
                                                                                    {
                                                                                        setup = lib.mkOption { readOnly = true ; type = lib.types.package ; } ;
                                                                                        specification = lib.mkOption { readOnly = true ; type = lib.types.package ; } ;
                                                                                        verification = lib.mkOption { readOnly = true ; type = lib.types.package ; } ;
                                                                                    } ;
                                                                            } ;
                                                                    exit-code = 112 ;
                                                                    expected-output = builtins.toJSON { exit-code = 112 ; exports = { ALPHA = "102" ; BETA = "156" ; GAMMA = "112" ; } ; name = name ; standard-error = "156" ; standard-output = "102175" ; text = text ; } ;
                                                                }
                                                                {
                                                                    arguments = [ "--export" "ALPHA" "102" "--export" "BETA" "156" "--export" "GAMMA" "112" ] ;
                                                                    standard-input = 175 ;
                                                                } ;
                                            } ;
                                    implementation = output implementation ;
                                } ;
            } ;
}