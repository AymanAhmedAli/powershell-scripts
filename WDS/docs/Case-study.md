# Lab exercise — investigate a failed domain join

[Project overview](../README.md) · [Runbook](Runbook.md)

In this fictional scenario, a test workstation completes Windows setup but fails the domain join. The CSV records the failed stage. Use the checks below to investigate possible causes without assuming one.

## Evidence to collect in the lab

| Question | Evidence | Decision |
| --- | --- | --- |
| Did the client discover a domain controller? | Compare configured resolvers and domain service records across attempts. | If discovery fails, investigate DNS before changing the account. |
| Which adapter carried the traffic? | Compare routes to the selected controller and their source addresses. | Investigate a path change only if the captured evidence supports it. |
| Did the controller reject the join? | Match the attempt time to the result in Windows debug NetSetup.log. | Check the relevant permission or account state before retrying. |
| Did the retry persist? | Verify expected membership and trust after restart. | Record Domain as Pass only after verification. |

## Translate the scenario into a pilot record

The following fictional record preserves earlier successes and prevents an application failure from being inferred.

~~~csv
Site,Model,Run,Boot,Windows,Domain,Apps,Validation
North,Model-B,02,Pass,Pass,Fail,Pending,Pending
~~~

The report should return **Blocked** with **Domain** as the next review stage. Record the retry under a new run ID and archive the earlier row separately. Keep real addresses, account names and log contents private.

[Microsoft troubleshooting guidance](https://learn.microsoft.com/en-us/troubleshoot/windows-server/active-directory/domain-join-networking-errors)
