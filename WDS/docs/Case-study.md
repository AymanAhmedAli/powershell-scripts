# Windows installed, domain join failed

[Project overview](../README.md) · [Runbook](Runbook.md)

A workstation completed Windows setup but failed to join the domain with both Ethernet and Wi-Fi connected. A retry over Ethernet with Wi-Fi disabled succeeded. The change narrowed the investigation. The original evidence could not establish whether DNS, route selection or a transient failure explained the difference.

## What I would capture on the next occurrence

| Question | Evidence | Decision |
| --- | --- | --- |
| Did the client discover a domain controller? | Compare configured resolvers and domain service records across attempts. | If discovery fails, investigate DNS before changing the account. |
| Which adapter carried the traffic? | Compare routes to the selected controller and their source addresses. | Investigate a path change only if the captured evidence supports it. |
| Did the controller reject the join? | Match the attempt time to the result in Windows debug NetSetup.log. | Check the relevant permission or account state before retrying. |
| Did the retry persist? | Verify expected membership and trust after restart. | Record Domain as Pass only after verification. |

## Translate the incident into a pilot record

The following fictional record preserves earlier successes and prevents an application failure from being inferred.

~~~csv
Site,Model,Run,Boot,Windows,Domain,Apps,Validation
North,Lenovo,02,Pass,Pass,Fail,Pending,Pending
~~~

The report should return **Blocked** with **Domain** as the next review stage. Record the retry under a new run ID and archive the earlier row separately. Keep real addresses, account names and log contents private.

[Microsoft troubleshooting guidance](https://learn.microsoft.com/en-us/troubleshoot/windows-server/active-directory/domain-join-networking-errors)
