{
    inputs = { } ;
    outputs =
        { self } :
            {
                lib =
                    { input , output } :
                        let
                            check =
                                system : runNixOSTest :
                                    {
                                        ceiling ,
                                        directory ,
                                        group ,
                                        start
                                    } @arguments :
                                    {
                                        current ,
                                        next
                                    } :
                                        runNixOSTest
                                            {
                                                name = "check" ;
                                                nodes.client =
                                                    { config , pkgs , ... } :
                                                        {
                                                            config =
                                                                {
                                                                    environment.systemPackages =
                                                                        [
                                                                            (
                                                                                pkgs.writeShellApplication
                                                                                    {
                                                                                        name = "setup" ;
                                                                                        runtimeInputs = [ config.sequential.packages.setup ] ;
                                                                                        text = "sequential" ;
                                                                                    }
                                                                            )
                                                                            (
                                                                                pkgs.writeShellApplication
                                                                                    {
                                                                                        name = "use" ;
                                                                                        runtimeInputs = [ config.sequential.packages.use ] ;
                                                                                        text =
                                                                                            ''
                                                                                                CURRENT="$( sequential )"
                                                                                                if [[ "$CURRENT" != "${ current }" ]]
                                                                                                then
                                                                                                    echo "current is not right"
                                                                                                    exit 9
                                                                                                fi
                                                                                                NEXT="$( sequential )"
                                                                                                if [[ "$NEXT" != "${ next }" ]]
                                                                                                then
                                                                                                    echo "next is not right"
                                                                                                    exit 9
                                                                                                fi
                                                                                            '' ;
                                                                                    }
                                                                            )
                                                                        ] ;
                                                                    sequential = arguments ;
                                                                    users.users =
                                                                        {
                                                                            allowed = { extraGroups = [ group ] ; isRegularUser = true ; } ;
                                                                            not-allowed = { isRegularUser = true ; } ;
                                                                        } ;
                                                                } ;
                                                            imports = [ implementation ] ;
                                                        } ;
                                                testScript =
                                                    ''
                                                        client.wait_for_unit("multi-user.target")
                                                        client.succeed("setup")
                                                        client.failure("su -s /bin/sh -c use not-allowed")
                                                        client.succeed("su -s /bin/sh -c use allowed")
                                                    '' ;
                                            } ;
                            implementation =
                                { pkgs , config , ... } @module :
                                    let
                                        identified = input module ;
                                        in
                                            with identified ;
                                                {
                                                    config.execute =
                                                        { command , name , output } :
                                                            pkgs.writeShellApplication
                                                                {
                                                                    name = "execute" ;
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
                                                                                                    --arg COMMAND "${ lib.escapeShellArg command }" \
                                                                                                    --argjson ELAPSED "$ELAPSED" \
                                                                                                    --argjson EXIT_CODE "$EXIT_CODE" \
                                                                                                    --argjson EXPORTS "$EXPORTS_JSON" \
                                                                                                    --arg NAME "${ name }" \
                                                                                                    --arg OUTPUT "${ if output then "text" else "json" }" \
                                                                                                    --rawfile STANDARD_ERROR "$STANDARD_ERROR_FILE" \
                                                                                                    --argjson STANDARD_OUTPUT "$STANDARD_OUTPUT" \
                                                                                                    '{
                                                                                                        "after" : $AFTER ,
                                                                                                        "before" : $BEFORE ,
                                                                                                        "command" : $COMMAND ,
                                                                                                        "exit-code" : $EXIT_CODE ,
                                                                                                        "elapsed" : $ELAPSED ,
                                                                                                        "exports" : $EXPORTS ,
                                                                                                        "name" : $NAME ,
                                                                                                        "output" : $OUTPUT ,
                                                                                                        "standard-error" : $STANDARD_ERROR ,
                                                                                                        "standard-output" : $STANDARD_OUTPUT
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
                                                                                                    --arg COMMAND "${ lib.escapeShellArg command }" \
                                                                                                    --argjson ELAPSED "$ELAPSED" \
                                                                                                    --argjson EXIT_CODE "$EXIT_CODE" \
                                                                                                    --argjson EXPORTS "$EXPORTS_JSON" \
                                                                                                    --arg NAME "${ name }" \
                                                                                                    --arg OUTPUT "${ if output then "text" else "json" }" \
                                                                                                    --rawfile STANDARD_ERROR "$STANDARD_ERROR_FILE" \
                                                                                                    --rawfile STANDARD_OUTPUT "$STANDARD_OUTPUT_FILE" \
                                                                                                    '{
                                                                                                        "after" : $AFTER ,
                                                                                                        "before" : $BEFORE ,
                                                                                                        "command" : $COMMAND ,
                                                                                                        "exit-code" : $EXIT_CODE ,
                                                                                                        "elapsed" : $ELAPSED ,
                                                                                                        "exports" : $EXPORTS ,
                                                                                                        "name" : $NAME ,
                                                                                                        "output" : $OUTPUT ,
                                                                                                        "standard-error" : $STANDARD_ERROR ,
                                                                                                        "standard-output" : $STANDARD_OUTPUT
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
                                                                            EXIT_CODE=0
                                                                            EXPORTS_JSON="$( jq --null-input --sort-keys --args '$ARGS.positional | map(capture("^(?<name>[^=]+)=(?<value>.*)$") | { (.name) : .value } ) | add // {}' "${ "$" }{exports[@]}" )"
                                                                            export EXPORTS_JSON
                                                                            TEMPORARY_DIRECTORY="$( mktemp --suffix ".execute" --directory )"
                                                                            trap 'rm --recursive --force "$TEMPORARY_DIRECTORY"' EXIT
                                                                            cd "$TEMPORARY_DIRECTORY"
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
                                                                            if bash -c "${ lib.escapeShellArg command }" > "$STANDARD_OUTPUT_FILE" 2> "$STANDARD_ERROR_FILE"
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
                                                    options.execute = lib.mkOption { type = lib.types.functionTo lib.types.package ; } ;
                                                } ;
                            in
                                {
                                    check = check ;
                                    checks =
                                        system : runNixOSTest :
                                            {
                                                normal = check system runNixOSTest { ceiling = 133130 ; directory = "/build/sequential" ; group = "sequential-130" ; start = 104 ; } { current = "000104" ; next = "000105" ; } ;
                                                overflow = check system runNixOSTest { ceiling = 133130 ; directory = "/build/sequential" ; group = "sequential-189" ; start = 104 ; } { current = "133129" ; next = "000000" ; } ;
                                            } ;
                                    implementation = output implementation ;
                                } ;
            } ;
}